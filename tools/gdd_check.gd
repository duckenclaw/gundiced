extends SceneTree
## GDD drift check: compares every number in docs/gdd/**/*.md with the place in the game it comes
## from, and keeps the generated level maps, placement and key tables up to date.
##
## Check:   godot --headless --path . --script tools/gdd_check.gd
## Update:  godot --headless --path . --script tools/gdd_check.gd -- --write
## Exit code 1 if anything differs.
##
## The game has no data resources: its numbers are script constants, values set in scenes, and
## literals in the code. So each page lists its numbers under `params:` or `stats:` and says under
## `source:` where each one lives:
##
##   src/match/match.gd#BONUS_AP                     script constant
##   src/entities/weapons.gd#DATA.SNIPER.ammo        entry of a dictionary or array; enum names work as keys
##   src/ui/hud.gd#PlayerPanel.W                     constant of an inner class
##   src/match/match.gd#LEVELS.size                  number of entries
##   src/levels/corral.tscn#level:crates             counted in the painted level
##   project.godot#display/window/size/viewport_width   project setting
##   'src/match/match.gd#/ap -= (\d+)/'              first group of a regex, for literals in code
##   '= die_sides + bonus_ap'                        worked out from other numbers on the page
##
## Table rows that start with a `key` from the page have the value in their second cell; it is checked
## too. Text between <!-- gdd:... --> and <!-- /gdd --> is generated.
##
## Nothing is added to the tree, so no duel starts.

const DOCS := "res://docs/gdd"
const SECTIONS := ["params", "stats"]
const LEVELS := "res://src/levels"
## Groups of pieces a level page counts. The pieces are in src/board/pieces.gd.
const TOTALS := {
	"crates": ["crate"], "doors": ["door"], "decor": Pieces.DECOR,
	"pickups": ["sniper", "rpg", "molotov", "grenade", "shield", "shotgun", "lasso"], "plates": ["bonus-plate", "drain-plate"],
}

var _write := false
var _checked := 0
var _written := 0
var _problems: PackedStringArray = []
var _scenes: Dictionary = {}
## Level id -> the cells of everything painted in it, by GDD page
var _levels: Dictionary = {}
## Level id -> its map, one letter per cell
var _maps: Dictionary = {}


func _initialize() -> void:
	_write = "--write" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _run() -> void:
	_read_levels()
	for path in _md_files(DOCS):
		_check_page(path)
	for scene: Node in _scenes.values():
		if scene:
			scene.free()
	for p in _problems:
		printerr("DRIFT: " + p)
	print("gdd_check: %d values compared, %d problems, %d pages written" % [_checked, _problems.size(), _written])
	quit(1 if _problems.size() > 0 else 0)


func _check_page(md_path: String) -> void:
	var text := FileAccess.get_file_as_string(md_path)
	var page := md_path.trim_prefix("res://")
	var fm := _frontmatter(text)
	var sources: Dictionary = fm.get("source", {}) if fm.get("source") is Dictionary else {}
	var updated := text
	var values := {}

	for section in SECTIONS:
		if not (fm.get(section) is Dictionary):
			continue
		var block: Dictionary = fm[section]
		for key: String in block:
			if not sources.has(key):
				_problems.append("%s `%s` has no source" % [page, key])
				continue
			var actual: Variant = _resolve(str(sources[key]), values)
			if actual == null:
				_problems.append("%s `%s`: can't read %s" % [page, key, sources[key]])
				continue
			values[key] = actual
			_checked += 1
			if not _same(block[key], actual):
				if _write:
					updated = _set_frontmatter(updated, key, _format(actual))
				else:
					_problems.append("%s `%s` = %s, but %s is %s" % [page, key, block[key], sources[key], _format(actual)])
	for key: String in sources:
		if not values.has(key) and not _has_value(fm, key):
			_problems.append("%s has a source for `%s` but no value" % [page, key])

	updated = _check_tables(updated, values, page)
	updated = _check_generated(updated, page)
	if updated != text:
		var file := FileAccess.open(md_path, FileAccess.WRITE)
		file.store_string(updated)
		file.close()
		_written += 1


func _has_value(fm: Dictionary, key: String) -> bool:
	for section in SECTIONS:
		if fm.get(section) is Dictionary and fm[section].has(key):
			return true
	return false


# --- where the numbers live ---

func _resolve(source: String, values: Dictionary) -> Variant:
	if source.begins_with("="):
		var expression := Expression.new()
		if expression.parse(source.substr(1).strip_edges(), PackedStringArray(values.keys())) != OK:
			return null
		var result: Variant = expression.execute(values.values())
		return null if expression.has_execute_failed() else result
	var hash_at := source.find("#")
	if hash_at < 0:
		return null
	var file := source.substr(0, hash_at)
	var what := source.substr(hash_at + 1)
	if file == "project.godot":
		return ProjectSettings.get_setting(what)
	var path := "res://" + file
	if not FileAccess.file_exists(path):
		return null
	if what.begins_with("/") and what.ends_with("/"):
		var found := RegEx.create_from_string("(?s)" + what.substr(1, what.length() - 2)).search(FileAccess.get_file_as_string(path))
		return found.get_string(1).to_float() if found else null
	match file.get_extension():
		"gd":
			var parts := what.split(".")
			var value: Variant = (load(path) as Script).get_script_constant_map().get(parts[0])
			return _reach(value, parts.slice(1), load(path))
		"tscn":
			return _from_scene(file, what)
		"tres":
			return load(path).get(what)
		"gdshader":
			var uniform := RegEx.create_from_string("uniform\\s+\\w+\\s+" + what + "\\b[^=;]*=\\s*([-\\d.]+)")
			var match_ := uniform.search(FileAccess.get_file_as_string(path))
			return match_.get_string(1).to_float() if match_ else null
	return null


func _from_scene(file: String, what: String) -> Variant:
	var root := _scene(file)
	if root == null:
		return null
	if what.begins_with("level:"):
		return _measure(file.get_file().get_basename(), what.substr(6))
	var colon := what.find(":")
	var node := root.get_node_or_null(what.substr(0, colon))
	if node == null:
		return null
	var parts := what.substr(colon + 1).split(".")
	return _reach(node.get_indexed(parts[0]), parts.slice(1))


## Follows `parts` into arrays, dictionaries and inner classes. `script` knows the enum names.
func _reach(value: Variant, parts: PackedStringArray, script: Script = null) -> Variant:
	for part in parts:
		if value is Script:
			value = value.get_script_constant_map().get(part)
		elif part == "size" and (value is Array or value is Dictionary):
			value = value.size()
		elif value is Array and part.is_valid_int():
			value = value[part.to_int()]
		elif value is Dictionary:
			value = value.get(part, value.get(_enum_value(script, part)))
		elif value is Vector2 or value is Vector3:
			value = value[part]
		else:
			return null
	return value


func _enum_value(script: Script, name: String) -> Variant:
	if script:
		for constant: Variant in script.get_script_constant_map().values():
			if constant is Dictionary and constant.get(name) is int:
				return constant[name]
	return null


func _scene(file: String) -> Node:
	if not _scenes.has(file):
		var packed := load("res://" + file) as PackedScene
		_scenes[file] = packed.instantiate() if packed else null
	return _scenes[file]


# --- comparing and writing ---

func _same(doc_v: Variant, value: Variant) -> bool:
	if doc_v == null:
		return false
	if value is float or value is int:
		return (doc_v is float or doc_v is int) and _format(doc_v) == _format(value)
	if value is bool:
		return doc_v is bool and doc_v == value
	return str(doc_v) == _format(value).trim_prefix("\"").trim_suffix("\"") or _format(doc_v) == _format(value)


func _format(value: Variant) -> String:
	if value is int or value is float:
		var v := float(value)
		if is_equal_approx(v, roundf(v)):
			return str(int(roundf(v)))
		return str(snappedf(v, 0.01 if absf(v) >= 1.0 else 0.0001)) if not _is_short(v) else str(snappedf(v, 0.0001))
	if value is Color:
		return "\"#%s\"" % value.to_html(false).to_upper()
	if value is Vector2:
		return "[%s, %s]" % [_format(value.x), _format(value.y)]
	if value is Vector3:
		return "[%s, %s, %s]" % [_format(value.x), _format(value.y), _format(value.z)]
	if value is Array:
		return "[%s]" % ", ".join(value.map(func(item: Variant) -> String: return _format(item)))
	return str(value)


## Written with at most four decimals in the game, so it is shown in full.
func _is_short(value: float) -> bool:
	return absf(value - snappedf(value, 0.0001)) < 0.000005


func _set_frontmatter(text: String, key: String, value: String) -> String:
	var end := text.find("\n---", 3)
	var line := RegEx.create_from_string("(?m)^(  " + key + ":)(?: *\"[^\"\\n]*\"|[^\\n#]*?)( +#.*)?$")
	return line.sub(text.substr(0, end), "$1 " + value + "$2") + text.substr(end)


## Rows like | `jump_velocity` | 5.5 | ... |
func _check_tables(text: String, values: Dictionary, page: String) -> String:
	var row := RegEx.create_from_string("^\\| *`(\\w+)` *\\|([^|]*)\\|")
	var lines := text.split("\n")
	for i in lines.size():
		var found := row.search(lines[i])
		if found == null or not values.has(found.get_string(1)):
			continue
		var wanted := _format(values[found.get_string(1)]).replace("\"", "")
		_checked += 1
		if found.get_string(2).strip_edges() == wanted:
			continue
		if _write:
			lines[i] = "| `%s` | %s |%s" % [found.get_string(1), wanted, lines[i].substr(found.get_end())]
		else:
			_problems.append("%s table `%s` = %s, should be %s" % [page, found.get_string(1), found.get_string(2).strip_edges(), wanted])
	return "\n".join(lines)


func _check_generated(text: String, page: String) -> String:
	var marker := RegEx.create_from_string("(?s)<!-- gdd:(\\w+) (\\S+) -->\\n(.*?)<!-- /gdd -->")
	for found in marker.search_all(text):
		var wanted := _generate(found.get_string(1), found.get_string(2))
		_checked += 1
		if found.get_string(3) == wanted:
			continue
		if _write:
			text = text.replace(found.get_string(), "<!-- gdd:%s %s -->\n%s<!-- /gdd -->" % [found.get_string(1), found.get_string(2), wanted])
		else:
			_problems.append("%s: the generated table `%s %s` is out of date" % [page, found.get_string(1), found.get_string(2)])
	return text


# --- levels ---

## Reads what is painted in every level, straight from its scene.
func _read_levels() -> void:
	for file in DirAccess.get_files_at(LEVELS):
		if not file.ends_with(".tscn"):
			continue
		var root := _scene((LEVELS + "/" + file).trim_prefix("res://"))
		var painted := Pieces.painted(root)
		var cells := {}
		for piece: String in Pieces.DATA:
			if painted.has(piece):
				cells[Pieces.page(piece)] = cells.get(Pieces.page(piece), []) + painted[piece]
		_levels[file.get_basename()] = cells
		_maps[file.get_basename()] = LevelText.read(root)


func _measure(level: String, what: String) -> Variant:
	if not _levels.has(level):
		return null
	match what:
		"width": return Array(_maps[level]).map(func(row: String) -> int: return row.length()).max()
		"height": return _maps[level].size()
		"floor": return _cells(level, ["planks", "sand"]).size()
		"spawn_distance":
			var a: Vector2i = _cells(level, ["spawn-1"])[0]
			var b: Vector2i = _cells(level, ["spawn-2"])[0]
			return absi(a.x - b.x) + absi(a.y - b.y)
	return _cells(level, TOTALS[what]).size() if TOTALS.has(what) else null


## Cells of everything counted under `pages`, top left first.
func _cells(level: String, pages: Array) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for page: String in pages:
		out.append_array(_levels[level].get(page, []))
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return out


func _generate(kind: String, what: String) -> String:
	var out := ""
	match kind:
		"map":  # a level, one letter per cell
			out = "```text\n%s\n```\n" % "\n".join(_maps[what])
		"contents":  # everything in a level
			out = "| What | Count | Cells (column, row) |\n|---|---|---|\n"
			for thing: String in _levels[what]:
				var cells := _cells(what, [thing])
				if thing not in ["planks", "sand", "wall", "spawn-1", "spawn-2"]:
					out += "| %s | %d | %s |\n" % ["RPG" if thing == "rpg" else thing.capitalize(), cells.size(), _list(cells)]
		"where":  # every level something stands in
			out = "| Level | Count | Cells (column, row) |\n|---|---|---|\n"
			for level: String in _levels:
				var cells := _cells(level, [what])
				out += "| [%s](../levels/%s.md) | %d | %s |\n" % [level.capitalize(), level.replace("_", "-"), cells.size(), _list(cells)]
		"pieces":  # the palette, by layer
			out = "| Layer | Pieces, with their letter on the maps |\n|---|---|\n"
			for layer: String in Pieces.LAYERS:
				var on_it: PackedStringArray = []
				for piece: String in Pieces.DATA:
					if Pieces.DATA[piece]["layer"] == layer:
						on_it.append("%s `%s`" % [piece, Pieces.DATA[piece]["char"].replace("|", "\\|")])
				out += "| %s | %s |\n" % [layer, ", ".join(on_it)]
		"keys":  # the project's own input actions
			out = "| Action | Keys and buttons |\n|---|---|\n"
			for property in ProjectSettings.get_property_list():
				var action: String = property.name.trim_prefix("input/")
				if property.name.begins_with("input/") and not action.begins_with("ui_") and not action.begins_with("spatial_editor/"):
					var keys: PackedStringArray = []
					for event: InputEvent in ProjectSettings.get_setting(property.name).events:
						keys.append(OS.get_keycode_string(event.physical_keycode) if event is InputEventKey else Controls.event_name(event))
					out += "| `%s` | %s |\n" % [action, ", ".join(keys)]
	# Blank lines around it, or Obsidian may read the closing comment as a table row.
	return "\n" + out + "\n"


func _list(cells: Array[Vector2i]) -> String:
	if cells.is_empty():
		return "—"
	return " · ".join(cells.map(func(c: Vector2i) -> String: return "%d, %d" % [c.x, c.y]))


# --- tiny YAML-subset reader: maps (indent-nested), scalars, [a, b] lists ---

func _frontmatter(text: String) -> Dictionary:
	if not text.begins_with("---"):
		return {}
	var end := text.find("\n---", 3)
	if end < 0:
		return {}
	var root := {}
	var stack: Array = [[-1, root]]  # [indent, dict]
	for raw in text.substr(4, end - 4).split("\n"):
		var line := _strip_comment(raw)
		if line.strip_edges() == "" or line.strip_edges().begins_with("- "):
			continue
		var indent := line.length() - line.lstrip(" ").length()
		var colon := line.find(":")
		if colon < 0:
			continue
		var key := line.substr(0, colon).strip_edges()
		var rest := line.substr(colon + 1).strip_edges()
		while stack.size() > 1 and indent <= stack[-1][0]:
			stack.pop_back()
		var parent: Dictionary = stack[-1][1]
		if rest == "":
			var child := {}
			parent[key] = child
			stack.append([indent, child])
		else:
			parent[key] = _scalar(rest)
	return root


func _strip_comment(line: String) -> String:
	var quote := ""
	for i in line.length():
		var c := line[i]
		if quote != "":
			if c == quote:
				quote = ""
		elif c == "\"" or c == "'":
			quote = c
		elif c == "#" and (i == 0 or line[i - 1] == " "):
			return line.substr(0, i).rstrip(" ")
	return line


func _scalar(s: String) -> Variant:
	if s.begins_with("[") and s.ends_with("]"):
		var out: Array = []
		for part in s.substr(1, s.length() - 2).split(",", false):
			out.append(_scalar(part.strip_edges()))
		return out
	for quote in ["\"", "'"]:
		if s.length() >= 2 and s.begins_with(quote) and s.ends_with(quote):
			return s.substr(1, s.length() - 2)
	match s:
		"true": return true
		"false": return false
		"null", "~": return null
	if s.is_valid_int():
		return s.to_int()
	if s.is_valid_float():
		return s.to_float()
	return s


func _md_files(dir: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var da := DirAccess.open(dir)
	if da == null:
		return out
	for f in da.get_files():
		if f.ends_with(".md"):
			out.append(dir.path_join(f))
	for d in da.get_directories():
		if not d.begins_with("_"):
			out.append_array(_md_files(dir.path_join(d)))
	return out
