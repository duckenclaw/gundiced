class_name OptionsPanel
extends PanelContainer
## Sound, screen, who plays with what, and every key and button. Changes count at
## once and are saved. Used by the main menu and the duel menu.

signal closed

const ROW := preload("res://addons/settings_kit/rebind_container.tscn")
const ROW_HEIGHT := 38.0

var _settings: Node
var _rows: Array[Node] = []
var _before := {}  ## action -> events, from when a row started listening
var _who: Label
var _back: Button


func _ready() -> void:
	_settings = get_node("/root/GameSettings")
	add_theme_stylebox_override("panel", Hud.box(Hud.BG_SOLID, Color(0.55, 0.36, 0.2), 28))
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 48)
	add_child(columns)
	_build_settings(columns)
	_build_keys(columns)
	_settings.controls_changed.connect(_refresh_who)
	_refresh_who()


func open() -> void:
	show()
	_back.grab_focus()


func close() -> void:
	_settings.save_settings()
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _build_settings(parent: Node) -> void:
	var col := _column(parent, "OPTIONS")
	Hud.text(col, 18).text = "Volume"
	var volume := HSlider.new()
	volume.custom_minimum_size = Vector2(320, 30)
	volume.step = 5
	volume.value = _settings.master_volume
	volume.value_changed.connect(func(v: float) -> void:
		_settings.master_volume = v
		_settings.apply_audio_settings()
		Sfx.named("step"))
	col.add_child(volume)
	_toggle(col, "Fullscreen", _settings.screen_mode != DisplayServer.WINDOW_MODE_WINDOWED, func(on: bool) -> void:
		_settings.screen_mode = DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED
		_settings.apply_graphics_settings())
	_toggle(col, "Always share the controls", Controls.always_share, _settings.set_sharing)
	_toggle(col, "Swap the players' controls", Controls.swapped, _settings.set_swapped)
	_who = Hud.text(col, 16, Color(Hud.CREAM, 0.75))
	_who.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_who.custom_minimum_size = Vector2(320, 110)
	Hud.button(col, "Reset keys", 320).pressed.connect(func() -> void:
		_settings.reset_keybinds()
		_refresh_rows())
	_back = Hud.button(col, "Back", 320)
	_back.pressed.connect(close)


func _build_keys(parent: Node) -> void:
	var col := _column(parent, "KEYS")
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	col.add_child(head)
	for title: Array in [["", 130.0], ["Keyboard", 150.0], ["Gamepad", 150.0]]:
		var l := Hud.text(head, 16, Color(Hud.CREAM, 0.75))
		l.text = title[0]
		l.custom_minimum_size.x = title[1]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for action: String in _settings.REBINDABLE:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 12)
		col.add_child(line)
		for device: String in ["keyboard", "controller"]:
			_add_row(line, action, device)
	# Fixed, so there is always a way out.
	var note := Hud.text(col, 16, Color(Hud.CREAM, 0.75))
	note.text = "Menu:  %s  or  %s" % [Controls.name_of(&"menu", false), Controls.name_of(&"menu", true)]


func _add_row(line: Node, action: String, device: String) -> void:
	var row := ROW.instantiate()
	row.action = action
	row.device_type = device
	line.add_child(row)
	row.add_theme_constant_override("separation", 12)
	row.action_name.custom_minimum_size = Vector2(130, ROW_HEIGHT)
	row.action_name.visible = device == "keyboard"
	row.action_hotkey.custom_minimum_size = Vector2(150, ROW_HEIGHT)
	Hud.style_button(row.action_hotkey, 18)
	row.action_hotkey.toggled.connect(_on_listening.bind(row))
	_rows.append(row)


## A row changes the Input Map by itself. Afterwards: keep the menu key free, and if
## another action had the new key, give it this one's old key.
func _on_listening(on: bool, row: Node) -> void:
	if on:
		for action: String in _settings.REBINDABLE:
			_before[action] = InputMap.action_get_events(action)
		return
	if _before.is_empty():
		return
	var pad: bool = row.device_type == "controller"
	var mine := _of_device(InputMap.action_get_events(row.action), pad)
	var old := _of_device(_before[row.action], pad)
	if mine != old and not mine.is_empty():
		var event: InputEvent = mine[0]
		if event is InputEventKey and event.physical_keycode:
			var clean := InputEventKey.new()
			clean.physical_keycode = event.physical_keycode
			event = clean
		else:
			event.device = -1  # any gamepad
		if event.is_action("menu"):
			_set_events(row.action, old, pad)
		else:
			_set_events(row.action, [event], pad)
			for action: String in _settings.REBINDABLE:
				if action != row.action and event.is_action(action):
					var kept := _of_device(InputMap.action_get_events(action), pad).filter(
						func(e: InputEvent) -> bool: return not e.is_match(event))
					_set_events(action, kept if not kept.is_empty() else old, pad)
		_settings.save_keybinds()
	_before.clear()
	_refresh_rows()


func _of_device(events: Array, pad: bool) -> Array:
	return events.filter(func(e: InputEvent) -> bool: return Controls.is_pad(e) == pad)


func _set_events(action: String, events: Array, pad: bool) -> void:
	for e in _of_device(InputMap.action_get_events(action), pad):
		InputMap.action_erase_event(action, e)
	for e: InputEvent in events:
		InputMap.action_add_event(action, e)


func _refresh_rows() -> void:
	for row in _rows:
		row.set_action_hotkey()


func _refresh_who() -> void:
	_who.text = Controls.summary()


func _column(parent: Node, title: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	parent.add_child(col)
	Hud.text(col, 32, Hud.GOLD).text = title
	return col


func _toggle(parent: Node, text: String, on: bool, changed: Callable) -> void:
	var b := Hud.button(parent, "", 320, 38)
	b.add_theme_font_size_override("font_size", 18)
	b.toggle_mode = true
	b.button_pressed = on
	var show_state := func(now: bool) -> void: b.text = "%s:  %s" % [text, "on" if now else "off"]
	show_state.call(on)
	b.toggled.connect(show_state)
	b.toggled.connect(changed)
