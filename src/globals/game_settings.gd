extends SettingsManager
## Settings autoload (registered as "GameSettings").
##
## Inherits persistence/apply logic from SettingsManager (addons/settings_kit), and
## adds who plays with what (see Controls). The default bindings live in
## project.godot's Input Map.

## Someone's controls are different now: a gamepad came or went, or a setting changed.
signal controls_changed

## Where the last online duel was joined, to fill in next time.
var last_address := ""

const REBINDABLE: Array[String] = [
	"move_up", "move_down", "move_left", "move_right",
	"shoot", "shield", "cancel", "end_turn", "rematch",
]


func _ready() -> void:
	rebindable_actions = REBINDABLE
	super()
	Input.joy_connection_changed.connect(func(_pad: int, _on: bool) -> void: _hand_out())
	_hand_out()


func set_sharing(always: bool) -> void:
	Controls.always_share = always
	_hand_out(true)


func set_swapped(swapped: bool) -> void:
	Controls.swapped = swapped
	_hand_out(true)


func set_online_player(player: int) -> void:
	if Controls.online_player != player:
		Controls.online_player = player
		_hand_out(true)
		controls_changed.emit()


func _hand_out(anew := false) -> void:
	if Controls.refresh(Input.get_connected_joypads(), anew):
		controls_changed.emit()


func load_settings() -> void:
	super()
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	Controls.always_share = config.get_value("controls", "always_share", false)
	Controls.swapped = config.get_value("controls", "swapped", false)
	last_address = config.get_value("online", "last_address", "")


func save_settings() -> void:
	super()
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("controls", "always_share", Controls.always_share)
	config.set_value("controls", "swapped", Controls.swapped)
	config.set_value("online", "last_address", last_address)
	config.save(SETTINGS_PATH)


## Back to the keys in the Input Map.
func reset_keybinds() -> void:
	InputMap.load_from_project_settings()
	_ensure_ui_joypad_bindings()
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK and config.has_section("keybinds"):
		config.erase_section("keybinds")
		config.save(SETTINGS_PATH)
