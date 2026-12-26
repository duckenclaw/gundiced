class_name OnlinePanel
extends PanelContainer
## Host or join a duel, then pick a level. Used by the main menu.

signal closed

const WIDTH := 460.0

var _online: Node
var _settings: Node
var _col: VBoxContainer
var _address: LineEdit


func _ready() -> void:
	_online = get_node("/root/Online")
	_settings = get_node("/root/GameSettings")
	add_theme_stylebox_override("panel", Hud.box(Hud.BG_SOLID, Color(0.55, 0.36, 0.2), 28))
	_col = VBoxContainer.new()
	_col.custom_minimum_size.x = WIDTH
	_col.add_theme_constant_override("separation", 10)
	add_child(_col)
	_online.lobby_changed.connect(open)
	_online.lost.connect(_show_start)


func open() -> void:
	show()
	if not _online.connected:
		_show_start()
	elif _online.me == 0:
		_show_levels()
	else:
		_clear("CONNECTED")
		_say("You are player 2. The other player is picking a level.")
		_back("Leave").grab_focus()


func close() -> void:
	_online.close()
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _show_start(problem := "") -> void:
	_clear("PLAY ONLINE")
	if problem != "":
		_say(problem, Hud.GOLD)
	var host := _button("Host a duel", _host)
	_say("Or join one. Type the address the host sees:")
	_address = LineEdit.new()
	_address.text = _settings.last_address
	_address.placeholder_text = "192.168.0.10"
	_address.max_length = 100
	_address.custom_minimum_size.y = 46
	_address.add_theme_font_size_override("font_size", 22)
	_address.add_theme_stylebox_override("normal", Hud.box(Color(0.07, 0.05, 0.04), Color(0.55, 0.36, 0.2), 8))
	_address.add_theme_stylebox_override("focus", Hud.box(Color(0.07, 0.05, 0.04), Hud.GOLD, 8))
	_address.text_submitted.connect(func(_t: String) -> void: _join())
	_col.add_child(_address)
	_button("Join", _join)
	_back("Back")
	host.grab_focus()


func _host() -> void:
	if _online.host() != OK:
		_show_start("Can't host. Is another copy of the game hosting already?")
		return
	_clear("WAITING FOR A PLAYER")
	var addresses: PackedStringArray = _online.local_addresses()
	if addresses.is_empty():
		_say("This computer isn't in a network.", Hud.GOLD)
	else:
		_say("In the same network, the other player joins with:")
		_say("\n".join(addresses), Hud.GOLD, 28)
		_button("Copy the address", func() -> void: DisplayServer.clipboard_set(addresses[0]))
	_say("Over the internet they need your public address, and your router has to pass on UDP port %d." % _online.PORT)
	_back("Cancel").grab_focus()


func _join() -> void:
	var address := _address.text.strip_edges()
	if address == "":
		_address.grab_focus()
		return
	_settings.last_address = address
	_settings.save_settings()
	if _online.join(address) != OK:
		_show_start("That address doesn't work.")
		return
	_clear("JOINING")
	_say("Looking for %s ..." % address)
	_back("Cancel").grab_focus()


func _show_levels() -> void:
	_clear("PICK A LEVEL")
	_say("The other player is here. You are player 1.")
	var first: Button
	for i in Match.LEVELS.size():
		var b := _button(Match.LEVELS[i]["name"], _online.start_duel.bind(i))
		first = first if first else b
	_back("Leave")
	first.grab_focus()


func _clear(title: String) -> void:
	for child in _col.get_children():
		_col.remove_child(child)
		child.queue_free()
	Hud.text(_col, 32, Hud.GOLD).text = title


func _say(text: String, color := Hud.CREAM, font_size := 18) -> void:
	var l := Hud.text(_col, font_size, color)
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = WIDTH


func _button(text: String, pressed: Callable) -> Button:
	var b := Hud.button(_col, text, WIDTH, 48)
	b.pressed.connect(pressed)
	return b


func _back(text: String) -> Button:
	return _button(text, close)
