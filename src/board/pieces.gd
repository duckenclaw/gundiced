class_name Pieces
## Every piece a level can be painted with. One entry makes a tile in the palette
## (run tools/make_palette.gd), tells Board what to build, and names the piece in the GDD.
##
##   tile   where it is in the palette. Never move a tile: painted levels point at it.
##   layer  the layer it belongs on, so that a door and a crate can share a cell.
##   char   its letter in the maps of the GDD and in the tests (see LevelText).
##   page   the GDD page it is counted under, if that isn't its own name.
##   tex    picture; box: its size on the tile in pixels.

const PALETTE := "res://src/levels/palette.tres"
const LAYERS := ["Floor", "Marks", "Things", "Doors"]

const DATA := {
	"planks": {"tile": Vector2i(0, 0), "layer": "Floor", "char": ".", "tex": "res://assets/tiles/floor_planks.png"},
	"sand": {"tile": Vector2i(1, 0), "layer": "Floor", "char": ",", "tex": "res://assets/tiles/floor_sand.png"},
	"wall": {"tile": Vector2i(2, 0), "layer": "Floor", "char": "#", "tex": "res://assets/tiles/wall.png"},

	"spawn-1": {"tile": Vector2i(0, 1), "layer": "Things", "char": "1", "tex": "res://assets/players/player1.png", "box": 60},
	"spawn-2": {"tile": Vector2i(1, 1), "layer": "Things", "char": "2", "tex": "res://assets/players/player2.png", "box": 60},

	"crate": {"tile": Vector2i(0, 2), "layer": "Things", "char": "B", "tex": "res://assets/props/crate.png", "box": 60},
	"barrel": {"tile": Vector2i(1, 2), "layer": "Things", "char": "b", "tex": "res://assets/props/barrel.png", "box": 58},
	"cactus": {"tile": Vector2i(2, 2), "layer": "Things", "char": "c", "tex": "res://assets/props/cactus.png", "box": 58},
	"rock": {"tile": Vector2i(3, 2), "layer": "Things", "char": "r", "tex": "res://assets/props/rock.png", "box": 58},
	"hay": {"tile": Vector2i(4, 2), "layer": "Things", "char": "h", "tex": "res://assets/props/hay.png", "box": 58},
	"trough": {"tile": Vector2i(5, 2), "layer": "Things", "char": "t", "tex": "res://assets/props/trough.png", "box": 58},

	"sniper": {"tile": Vector2i(0, 3), "layer": "Things", "char": "S", "tex": "res://assets/weapons/sniper-rifle.png", "box": 54},
	"rpg": {"tile": Vector2i(1, 3), "layer": "Things", "char": "R", "tex": "res://assets/weapons/rpg.png", "box": 54},
	"molotov": {"tile": Vector2i(2, 3), "layer": "Things", "char": "M", "tex": "res://assets/weapons/molotov.png", "box": 54},
	"grenade": {"tile": Vector2i(3, 3), "layer": "Things", "char": "G", "tex": "res://assets/weapons/grenade.png", "box": 54},
	"shield": {"tile": Vector2i(4, 3), "layer": "Things", "char": "D", "tex": "res://assets/weapons/shield.png", "box": 54},

	"bonus-plate": {"tile": Vector2i(0, 4), "layer": "Marks", "char": "+", "tex": "res://assets/props/plate_bonus.png", "box": 58},
	"drain-plate": {"tile": Vector2i(1, 4), "layer": "Marks", "char": "-", "tex": "res://assets/props/plate_drain.png", "box": 58},

	# A door lies on one edge of its cell and hangs on one end of it.
	"door-left-top": {"tile": Vector2i(0, 5), "layer": "Doors", "char": "|", "page": "door", "edge": Vector2i.LEFT, "hinge": Vector2i.UP},
	"door-left-bottom": {"tile": Vector2i(1, 5), "layer": "Doors", "char": "!", "page": "door", "edge": Vector2i.LEFT, "hinge": Vector2i.DOWN},
	"door-top-left": {"tile": Vector2i(2, 5), "layer": "Doors", "char": "_", "page": "door", "edge": Vector2i.UP, "hinge": Vector2i.LEFT},
	"door-top-right": {"tile": Vector2i(3, 5), "layer": "Doors", "char": "~", "page": "door", "edge": Vector2i.UP, "hinge": Vector2i.RIGHT},
}

const DECOR := ["barrel", "cactus", "rock", "hay", "trough"]
const PICKUPS := {
	"sniper": Weapons.Kind.SNIPER, "rpg": Weapons.Kind.RPG, "molotov": Weapons.Kind.MOLOTOV,
	"grenade": Weapons.Kind.GRENADE, "shield": Pickup.SHIELD,
}


## Everything painted under `level`, whichever layer it is on: piece -> cells, top left first.
static func painted(level: Node) -> Dictionary:
	var out := {}
	for layer in level.get_children():
		if not (layer is TileMapLayer and layer.tile_set and layer.tile_set.resource_path == PALETTE):
			continue
		for cell: Vector2i in layer.get_used_cells():
			var piece := named(layer.get_cell_atlas_coords(cell))
			if piece == "":
				push_warning("'%s' has a tile at %s that isn't in the palette any more" % [level.name, cell])
				continue
			if not out.has(piece):
				out[piece] = [] as Array[Vector2i]
			out[piece].append(cell)
	for piece: String in out:
		out[piece].sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return out


static func named(tile: Vector2i) -> String:
	for piece: String in DATA:
		if DATA[piece]["tile"] == tile:
			return piece
	return ""


static func page(piece: String) -> String:
	return DATA[piece].get("page", piece)
