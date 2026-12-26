@tool
class_name Board
extends Node2D
## A level, and the single source of truth for grid rules: walkability, pushing,
## doors, shot tracing and explosions.
##
## A level is painted in the editor: select one of its layers (Floor, Marks,
## Things, Doors) and pick from the palette in the TileMap panel. Pieces lists
## what there is. When the duel starts, the board hides the paint and builds the
## real thing from it.

const TILE_PLANKS := preload("res://assets/tiles/floor_planks.png")
const TILE_SAND := preload("res://assets/tiles/floor_sand.png")
const TILE_WALL := preload("res://assets/tiles/wall.png")
enum Src { PLANKS, SAND, WALL }
const ATLAS_SPAN := 4
## AP it takes to walk onto mud. Anywhere else it is 1.
const MUD_COST := 2

@export var level_name := "Untitled"

var floor_layer: TileMapLayer
var wall_layer: TileMapLayer
var props: Node2D  ## y-sorted: crates, obstacles, players, doors
var ground: Node2D  ## under props: plates, pickups, hazards
var overlay: Node2D  ## aim preview, drawn above props
var ghost: TurnGhost  ## replay of the previous player's turn
var spawns: Array[Vector2i] = []
var _walls := {}
var _floors := {}
var _mud := {}
var _rails := {}  ## cell -> direction
var _buttons := {}  ## gate piece -> cells of its buttons
var _gates := {}  ## gate piece -> gates


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if get_tree().current_scene == self:
		# Run on its own with F6: play a duel on it.
		Match.level_path = scene_file_path
		get_tree().change_scene_to_file.call_deferred("res://src/match/match.tscn")
		return
	_build()


func _get_configuration_warnings() -> PackedStringArray:
	var out: PackedStringArray = []
	var painted := Pieces.painted(self)
	for piece in ["spawn-1", "spawn-2"]:
		var count: int = painted.get(piece, []).size()
		if count != 1:
			out.append("Paint %s exactly once (now %d)." % [piece, count])
	var ground_cells: Array = painted.get("planks", []) + painted.get("sand", [])
	for piece: String in painted:
		if Pieces.DATA[piece]["layer"] == "Floor":
			continue
		for c: Vector2i in painted[piece]:
			if c not in ground_cells:
				out.append("%s at %s has no floor under it." % [piece, c])
	return out


func _build() -> void:
	var painted := Pieces.painted(self)
	for layer in get_children():
		if layer is TileMapLayer:
			layer.visible = false

	var ts := _make_tileset()
	floor_layer = TileMapLayer.new()
	floor_layer.name = "FloorArt"
	floor_layer.tile_set = ts
	add_child(floor_layer)
	var shadow := WallShadow.new()
	shadow.board = self
	add_child(shadow)
	var grid_lines := GridLines.new()
	grid_lines.board = self
	add_child(grid_lines)
	ground = Node2D.new()
	ground.name = "Ground"
	add_child(ground)
	ghost = TurnGhost.new()
	ghost.name = "TurnGhost"
	add_child(ghost)
	wall_layer = TileMapLayer.new()
	wall_layer.name = "WallArt"
	wall_layer.tile_set = ts
	add_child(wall_layer)
	props = Node2D.new()
	props.name = "Props"
	props.y_sort_enabled = true
	add_child(props)
	overlay = AimOverlay.new()
	overlay.name = "Overlay"
	overlay.board = self
	add_child(overlay)

	# In the order of the table, so every copy of the game builds the same board.
	for piece: String in Pieces.DATA:
		for c: Vector2i in painted.get(piece, []):
			_build_piece(piece, c)
	grid_lines.queue_redraw()
	shadow.queue_redraw()
	update_gates()


func _build_piece(piece: String, c: Vector2i) -> void:
	match piece:
		"planks":
			_set_floor(c, Src.PLANKS)
		"sand":
			_set_floor(c, Src.SAND)
		"wall":
			_walls[c] = true
			wall_layer.set_cell(c, Src.WALL, _atlas(c))
		"spawn-1", "spawn-2":
			spawns.append(c)
		"crate":
			var crate := Crate.new()
			crate.place(c)
			props.add_child(crate)
		"explosive-barrel":
			var barrel := ExplosiveBarrel.new()
			barrel.board = self
			barrel.place(c)
			props.add_child(barrel)
		"mud":
			_mud[c] = true
			_build_mark(piece, c)
		"rail-right", "rail-down", "rail-left", "rail-up":
			_rails[c] = Pieces.DATA[piece]["dir"]
			_build_mark(piece, c)
		"button-red", "button-green", "button-purple":
			var opens: String = Pieces.DATA[piece]["opens"]
			_buttons[opens] = _buttons.get(opens, []) + [c]
			_build_mark(piece, c)
		"gate-red", "gate-green", "gate-purple":
			var gate := Gate.new()
			gate.texture = load(Pieces.DATA[piece]["tex"])
			gate.place(c)
			props.add_child(gate)
			_gates[piece] = _gates.get(piece, []) + [gate]
		"bonus-plate", "drain-plate":
			var s := SpecialCell.new()
			s.effect = SpecialCell.Effect.AP_BONUS if piece == "bonus-plate" else SpecialCell.Effect.AP_DRAIN
			s.place(c)
			ground.add_child(s)
		_:
			var data: Dictionary = Pieces.DATA[piece]
			if piece in Pieces.DECOR:
				var o := Obstacle.new()
				o.texture = load(data["tex"])
				o.place(c)
				props.add_child(o)
			elif Pieces.PICKUPS.has(piece):
				var p := Pickup.new()
				p.kind = Pieces.PICKUPS[piece]
				p.place(c)
				ground.add_child(p)
			elif data["layer"] == "Doors":
				var d := Door.new()
				d.setup(c, data["edge"] == Vector2i.LEFT, data["hinge"] in [Vector2i.DOWN, Vector2i.RIGHT])
				props.add_child(d)


## Something flat that only has to be seen.
func _build_mark(piece: String, c: Vector2i) -> void:
	var data: Dictionary = Pieces.DATA[piece]
	var sprite := Props.make_sprite(ground, load(data["tex"]), data["box"], false)
	sprite.position = Grid.to_world(c)
	sprite.rotation = Vector2(data.get("dir", Vector2i.RIGHT)).angle()


func _set_floor(c: Vector2i, src: int) -> void:
	_floors[c] = true
	floor_layer.set_cell(c, src, _atlas(c))


## Tile textures are 256 px and span 4x4 cells, so each cell picks its slice.
func _atlas(c: Vector2i) -> Vector2i:
	return Vector2i(posmod(c.x, ATLAS_SPAN), posmod(c.y, ATLAS_SPAN))


func _make_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(Grid.CELL, Grid.CELL)
	for tex in [TILE_PLANKS, TILE_SAND, TILE_WALL]:
		var src := TileSetAtlasSource.new()
		src.texture = tex
		src.texture_region_size = Vector2i(Grid.CELL, Grid.CELL)
		for ax in ATLAS_SPAN:
			for ay in ATLAS_SPAN:
				src.create_tile(Vector2i(ax, ay))
		ts.add_source(src)
	return ts


# --- Queries -----------------------------------------------------------------

func is_wall(c: Vector2i) -> bool:
	return _walls.has(c)


func is_floor(c: Vector2i) -> bool:
	return _floors.has(c) and not _walls.has(c)


## Floor with nothing solid standing on it (players count as solid).
func is_open_floor(c: Vector2i) -> bool:
	return is_floor(c) and occupant_at(c) == null


func used_rect() -> Rect2:
	var r := Rect2i()
	var first := true
	for c in _floors.keys() + _walls.keys():
		if first:
			r = Rect2i(c, Vector2i.ONE)
			first = false
		else:
			r = r.expand(c).expand(c + Vector2i.ONE)
	return Rect2(Vector2(r.position) * Grid.CELL, Vector2(r.size) * Grid.CELL)


func floor_cells() -> Array:
	return _floors.keys()


## Crate, obstacle or living player on `c`.
func occupant_at(c: Vector2i) -> Node:
	for n in get_tree().get_nodes_in_group("occupant"):
		if n.cell == c and not n.is_queued_for_deletion():
			return n
	return null


func door_between(a: Vector2i, b: Vector2i) -> Door:
	for d in get_tree().get_nodes_in_group("door"):
		if d.spans(a, b):
			return d
	return null


func doors_touching(cells: Array) -> Array:
	var out := []
	for d in get_tree().get_nodes_in_group("door"):
		var e: Array[Vector2i] = d.edge()
		if e[0] in cells or e[1] in cells:
			out.append(d)
	return out


func pickup_at(c: Vector2i) -> Pickup:
	for p in get_tree().get_nodes_in_group("pickup"):
		if p.cell == c:
			return p
	return null


func special_at(c: Vector2i) -> SpecialCell:
	for s in get_tree().get_nodes_in_group("special_cell"):
		if s.cell == c:
			return s
	return null


func is_deadly(c: Vector2i) -> bool:
	for h in get_tree().get_nodes_in_group("hazard"):
		if h.is_deadly(c):
			return true
	return false


## AP it takes to walk onto `c`.
func move_cost(c: Vector2i) -> int:
	return MUD_COST if _mud.has(c) else 1


# --- Movement ------------------------------------------------------------------

## Opens gates whose button has something on it and closes the others. Call it
## whenever something has moved or broken.
func update_gates() -> void:
	for piece: String in _gates:
		var pressed: bool = _buttons.get(piece, []).any(func(c: Vector2i) -> bool: return occupant_at(c) != null)
		for gate: Gate in _gates[piece]:
			gate.set_open(pressed or (gate.is_open and occupant_at(gate.cell) != null))


## Everything on a rail that can be moved rides one cell along, if there is room.
## Whoever is in front goes first, so a full row moves together. Returns true if anything moved.
func run_rails() -> bool:
	var moved := []
	var again := true
	while again:
		again = false
		for c: Vector2i in _rails:
			var rider := occupant_at(c)
			var to: Vector2i = c + _rails[c]
			if rider == null or rider in moved or not (rider is Crate or rider is Player):
				continue
			if not is_open_floor(to) or door_between(c, to):
				continue
			moved.append(rider)
			again = true
			if rider is Player:
				rider.carry([to] as Array[Vector2i])
			else:
				rider.slide_to(to)
	update_gates()
	return not moved.is_empty()


## Can `crate` (and the chain behind it) move one cell along `dir`? Does not move.
func can_push(crate: Crate, dir: Vector2i) -> bool:
	var to := crate.cell + dir
	if not is_floor(to) or door_between(crate.cell, to):
		return false
	var o := occupant_at(to)
	if o == null:
		return true
	return o is Crate and can_push(o, dir)


## Moves the whole chain; call only after can_push() returned true.
func push(crate: Crate, dir: Vector2i) -> void:
	var o := occupant_at(crate.cell + dir)
	if o is Crate:
		push(o, dir)
	crate.slide_to(crate.cell + dir)


# --- Shots ---------------------------------------------------------------------

## Walks a straight shot from `from` (exclusive) along `dir`.
## Returns {hits: [nodes hit in order], end: last cell reached, stop: Node|null,
## blast: cell an explosive detonates in}. With `pierce`, crates and doors are
## hit but do not stop the shot.
func trace(from: Vector2i, dir: Vector2i, pierce := false, max_cells := 40) -> Dictionary:
	var hits := []
	var cell := from
	var stop: Node = null
	var blast := from
	for i in max_cells:
		var next := cell + dir
		var door := door_between(cell, next)
		if door:
			hits.append(door)
			if not pierce:
				stop = door
				blast = cell
				break
		if not is_floor(next):
			blast = cell
			break
		var o := occupant_at(next)
		cell = next
		if o:
			hits.append(o)
			var passes := pierce and (o is Crate)
			if not passes:
				stop = o
				blast = next
				break
		blast = cell
	return {"hits": hits, "end": cell, "stop": stop, "blast": blast}


## Where a shot along `dir` from `from` visually ends, in world space.
func impact_point(from: Vector2i, dir: Vector2i, result: Dictionary) -> Vector2:
	var end: Vector2i = result["end"]
	var stop: Node = result["stop"]
	var p := Grid.to_world(end)
	if stop == null or stop is Door:
		p += Vector2(dir) * Grid.CELL * 0.5  # wall face / door on the edge
	if from == end and stop == null:
		p = Grid.to_world(from) + Vector2(dir) * Grid.CELL * 0.5
	return p


## A + explosion centred on `center`. `center_dir` is the travel direction used
## for whoever stands on the centre cell (ZERO = can't be shielded).
func explode(center: Vector2i, center_dir: Vector2i) -> void:
	var cells := Grid.cross(center)
	for c in cells:
		if is_floor(c):
			Fx.explosion(ground, Grid.to_world(c))
	Fx.shake(self, 14.0)
	Sfx.named("explosion", 1.0, 0.08)
	for d in doors_touching(cells):
		d.take_hit(Vector2i.ZERO)
	for c in cells:
		var o := occupant_at(c)
		if o == null or not o.has_method("take_hit"):
			continue
		var dir := center_dir if c == center else Grid.dir_towards(center, c)
		o.take_hit(dir)


# --- Inner drawing helpers ---------------------------------------------------------

class WallShadow extends Node2D:
	var board: Board

	func _draw() -> void:
		for c in board._walls.keys():
			var below: Vector2i = c + Vector2i.DOWN
			if board._floors.has(below) and not board._walls.has(below):
				var r := Rect2(Vector2(below) * Grid.CELL, Vector2(Grid.CELL, 14))
				draw_rect(r, Color(0, 0, 0, 0.35))
				draw_rect(Rect2(r.position + Vector2(0, 14), Vector2(Grid.CELL, 8)), Color(0, 0, 0, 0.15))


class GridLines extends Node2D:
	var board: Board

	func _draw() -> void:
		var col := Color(0, 0, 0, 0.12)
		for c in board._floors.keys():
			var r := Rect2(Vector2(c) * Grid.CELL, Vector2(Grid.CELL, Grid.CELL))
			draw_rect(r, col, false, 1.0)
