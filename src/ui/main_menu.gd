extends Control
## Title screen: pick an arena, read the controls, start a duel.

const MATCH_SCENE := "res://src/match/match.tscn"
const P1 := preload("res://assets/players/player1.png")
const P2 := preload("res://assets/players/player2.png")

var _t := 0.0
var _p1: TextureRect
var _p2: TextureRect
var _menu: VBoxContainer
var _who: Label
var _keys: Label
var _options: OptionsPanel


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.105, 0.078, 0.071)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var sand := TextureRect.new()
	sand.texture = preload("res://assets/tiles/floor_sand.png")
	sand.stretch_mode = TextureRect.STRETCH_TILE
	sand.set_anchors_preset(Control.PRESET_FULL_RECT)
	sand.modulate = Color(0.45, 0.35, 0.3)
	add_child(sand)

	_p1 = _portrait(P1)
	_p2 = _portrait(P2)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 9)
	add_child(col)
	_menu = col
	Hud.place(col, Control.PRESET_CENTER, Vector2(-300, -330), Vector2(600, 660))

	var title := Hud._label(col, 84, Color(1, 0.82, 0.3))
	title.text = "GUNDICED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sub := Hud._label(col, 20, Hud.CREAM)
	sub.text = "Roll the D6. Spend the AP. Don't get shot."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_spacer(8))

	var first: Button
	for lvl in Match.LEVELS:
		var b := Hud.button(col, lvl["name"], 320, 44)
		b.pressed.connect(_start.bind(lvl["path"]))
		if first == null:
			first = b
	var online: Button
	if not OS.has_feature("web"):  # browsers can't open or reach a port
		online = Hud.button(col, "Play online", 320, 44)
	var options := Hud.button(col, "Options and keys", 320, 44)
	var quit := Hud.button(col, "Quit", 320, 44)
	quit.pressed.connect(get_tree().quit)
	col.add_child(_spacer(6))
	_who = Hud._label(col, 18, Hud.GOLD)
	_who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_keys = Hud._label(col, 15, Color(Hud.CREAM, 0.8))
	_keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_options = OptionsPanel.new()
	_options.hide()
	center.add_child(_options)
	options.pressed.connect(func() -> void:
		_menu.hide()
		_options.open())
	_options.closed.connect(func() -> void:
		_menu.show()
		_refresh_help()
		options.grab_focus())
	if online:
		var panel := OnlinePanel.new()
		panel.hide()
		center.add_child(panel)
		online.pressed.connect(func() -> void:
			_menu.hide()
			panel.open())
		panel.closed.connect(func() -> void:
			_menu.show()
			online.grab_focus())
		if get_node("/root/Online").connected:
			# Back from a duel to pick another level.
			_menu.hide()
			panel.open.call_deferred()
	get_node("/root/GameSettings").controls_changed.connect(_refresh_help)
	_refresh_help()
	if _menu.visible:
		first.grab_focus()
	_process(0.0)


## Who plays with what, and every key of the devices in use.
func _refresh_help() -> void:
	_who.text = Controls.summary()
	var lines: PackedStringArray = []
	for pad: bool in [false, true]:
		if pad and not Controls.has_pads or not pad and not Controls.shared and not Controls.KEYBOARD in Controls.devices:
			continue
		var parts: PackedStringArray = ["%s move, aim" % Controls.move_keys(pad)]
		for action: Array in [[&"shoot", "aim, fire"], [&"cancel", "cancel"], [&"shield", "shield"],
				[&"end_turn", "end turn"], [&"rematch", "rematch"], [&"menu", "menu"]]:
			parts.append("%s %s" % [Controls.name_of(action[0], pad), action[1]])
		lines.append("  ·  ".join(parts))
	_keys.text = "\n".join(lines)


func _process(delta: float) -> void:
	_t += delta
	var vs := get_viewport_rect().size
	_p1.position = Vector2(40, vs.y * 0.5 - 150 + sin(_t * 2.0) * 8.0)
	_p2.position = Vector2(vs.x - 320, vs.y * 0.5 - 150 + sin(_t * 2.0 + 1.5) * 8.0)


func _start(path: String) -> void:
	Match.level_path = path
	get_node("/root/SceneManager").change_scene(MATCH_SCENE)


func _portrait(tex: Texture2D) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(r)
	r.size = Vector2(280, 300)
	return r


func _spacer(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c
