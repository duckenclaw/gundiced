extends SceneTree
## Makes the palette levels are painted with, from the table in src/board/pieces.gd.
## Run it after adding a piece, with an import in between so Godot sees the new picture:
##
##   godot --headless --path . --script tools/make_palette.gd
##   godot --headless --path . --import
##   godot --headless --path . --script tools/make_palette.gd

const SHEET := "res://assets/tiles/palette.png"
const CELL := Grid.CELL

func _initialize() -> void:
	var size := Vector2i.ZERO
	for piece: String in Pieces.DATA:
		size = size.max(Pieces.DATA[piece]["tile"] + Vector2i.ONE)
	var sheet := Image.create_empty(size.x * CELL, size.y * CELL, false, Image.FORMAT_RGBA8)
	for piece: String in Pieces.DATA:
		var data: Dictionary = Pieces.DATA[piece]
		var tile := _door(data) if data["layer"] == "Doors" else _picture(data)
		sheet.blend_rect(tile, Rect2i(0, 0, CELL, CELL), data["tile"] * CELL)
	sheet.save_png(SHEET)
	print("palette: %d pieces" % Pieces.DATA.size())
	var imported: Texture2D = load(SHEET) if ResourceLoader.exists(SHEET) else null
	if imported == null or Vector2i(imported.get_size()) != sheet.get_size():
		print("Now run an import, then this again to make the tile set.")
		quit()
		return

	var source := TileSetAtlasSource.new()
	source.resource_name = "Pieces"
	source.texture = imported
	source.texture_region_size = Vector2i(CELL, CELL)
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(CELL, CELL)
	tiles.add_custom_data_layer()
	tiles.set_custom_data_layer_name(0, "piece")
	tiles.set_custom_data_layer_type(0, TYPE_STRING)
	tiles.add_source(source, 0)
	for piece: String in Pieces.DATA:
		var at: Vector2i = Pieces.DATA[piece]["tile"]
		source.create_tile(at)
		source.get_tile_data(at, 0).set_custom_data("piece", piece)
	quit(ResourceSaver.save(tiles, Pieces.PALETTE))


func _picture(data: Dictionary) -> Image:
	var picture := _load(data["tex"])
	var tile := _empty()
	if not data.has("box"):  # a floor or wall: the corner of its texture
		tile.blit_rect(picture, Rect2i(0, 0, CELL, CELL), Vector2i.ZERO)
		return tile
	var k: float = data["box"] / float(maxi(picture.get_width(), picture.get_height()))
	picture.resize(roundi(picture.get_width() * k), roundi(picture.get_height() * k), Image.INTERPOLATE_LANCZOS)
	for i in Grid.DIRS.find(data.get("dir", Vector2i.RIGHT)):
		picture.rotate_90(CLOCKWISE)
	tile.blit_rect(picture, Rect2i(Vector2i.ZERO, picture.get_size()), (Vector2i(CELL, CELL) - picture.get_size()) / 2)
	return tile


## A plank on the edge it blocks, with a dark hinge at the end it hangs on.
func _door(data: Dictionary) -> Image:
	var upright: bool = data["edge"] == Vector2i.LEFT
	var plank := _load(Door.TEX.resource_path)
	plank.resize(CELL, int(Door.THICKNESS), Image.INTERPOLATE_LANCZOS)
	var tile := _empty()
	if upright:
		plank.rotate_90(CLOCKWISE)
	tile.blit_rect(plank, Rect2i(Vector2i.ZERO, plank.get_size()), Vector2i.ZERO)
	var hinge := Vector2i(1, 1)
	if data["hinge"] == Vector2i.DOWN:
		hinge.y = CELL - 13
	elif data["hinge"] == Vector2i.RIGHT:
		hinge.x = CELL - 13
	tile.fill_rect(Rect2i(hinge, Vector2i(12, 12)), Color("140d0a"))
	tile.fill_rect(Rect2i(hinge + Vector2i(3, 3), Vector2i(6, 6)), Color("ffd140"))
	return tile


func _empty() -> Image:
	return Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)


func _load(path: String) -> Image:
	var picture := (load(path) as Texture2D).get_image()
	picture.clear_mipmaps()
	picture.convert(Image.FORMAT_RGBA8)
	return picture
