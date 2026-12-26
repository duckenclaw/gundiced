class_name LevelText
## Levels as text, one letter per cell (Pieces.DATA has the letters). The tests write
## small boards this way, and the GDD shows a map of each level. Levels themselves are painted.


## Paints `text` onto `level`. Whatever isn't floor or wall gets `floor_piece` under it.
static func paint(level: Node, text: String, floor_piece := "planks") -> void:
	var by_char := {}
	for piece: String in Pieces.DATA:
		by_char[Pieces.DATA[piece]["char"]] = piece
	var layers := add_layers(level)
	var rows := text.split("\n")
	for y in rows.size():
		for x in rows[y].length():
			var piece: String = by_char.get(rows[y][x], "")
			if piece == "":
				if rows[y][x] != " ":
					push_warning("no piece for '%s'" % rows[y][x])
				continue
			var data: Dictionary = Pieces.DATA[piece]
			layers[data["layer"]].set_cell(Vector2i(x, y), 0, data["tile"])
			if data["layer"] != "Floor":
				layers["Floor"].set_cell(Vector2i(x, y), 0, Pieces.DATA[floor_piece]["tile"])


## The empty layers a level is painted on.
static func add_layers(level: Node) -> Dictionary:
	var out := {}
	for layer_name: String in Pieces.LAYERS:
		var layer := TileMapLayer.new()
		layer.name = layer_name
		layer.tile_set = load(Pieces.PALETTE)
		level.add_child(layer)
		layer.owner = level
		out[layer_name] = layer
	return out


## A map of what is painted under `level`. Where pieces share a cell, the topmost layer shows.
static func read(level: Node) -> PackedStringArray:
	var painted := Pieces.painted(level)
	var chars := {}
	var area := Rect2i()
	for layer: String in Pieces.LAYERS:
		for piece: String in painted:
			if Pieces.DATA[piece]["layer"] != layer:
				continue
			for cell: Vector2i in painted[piece]:
				area = Rect2i(cell, Vector2i.ONE) if chars.is_empty() else area.merge(Rect2i(cell, Vector2i.ONE))
				chars[cell] = Pieces.DATA[piece]["char"]
	var rows: PackedStringArray = []
	for y in range(area.position.y, area.end.y):
		var row := ""
		for x in range(area.position.x, area.end.x):
			row += chars.get(Vector2i(x, y), " ")
		rows.append(row.rstrip(" "))
	return rows
