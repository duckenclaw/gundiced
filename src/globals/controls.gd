class_name Controls
## Who plays with what. With two gamepads, or one and the keyboard, each player has
## their own; otherwise both share whatever is there and pass it on every turn.
## GameSettings calls refresh() when a gamepad comes or goes.

const KEYBOARD := -1
## What a player can do in a turn, in the order they win if two share a key.
const ACTIONS: Array[StringName] = [&"end_turn", &"shoot", &"cancel", &"shield",
	&"move_right", &"move_left", &"move_up", &"move_down"]
const MOVES := {
	&"move_right": Vector2i.RIGHT, &"move_left": Vector2i.LEFT,
	&"move_up": Vector2i.UP, &"move_down": Vector2i.DOWN,
}
## A stick acts once when pushed past the first, and again only after it is back under the second.
const STICK_PUSHED := 0.6
const STICK_BACK := 0.4

## Each player's device: a gamepad's number, or KEYBOARD.
static var devices: Array[int] = [KEYBOARD, KEYBOARD]
static var shared := true
static var has_pads := false
## The player on this side of an online duel, or -1. They play with whatever is there.
static var online_player := -1
## Settings: share even with gamepads connected, and give player 1 the gamepad.
static var always_share := false
static var swapped := false

## Whether the last action came from a gamepad; when sharing, the hints follow it.
static var last_was_pad := false

static var _axes := {}  ## Vector2i(gamepad, axis) -> last value
static var _tilted := {}  ## Vector2i(gamepad, stick) -> true while pushed


## Hands out the connected gamepads. Whoever has one keeps it, unless `anew`.
## Returns true if anyone's controls changed.
static func refresh(pads: Array[int], anew := false) -> bool:
	var before := [devices.duplicate(), shared]
	has_pads = not pads.is_empty()
	shared = online_player >= 0 or always_share or pads.is_empty()
	var free := pads.duplicate()
	for i in 2:
		if shared or anew or not devices[i] in free:
			devices[i] = KEYBOARD
		free.erase(devices[i])
	if not shared:
		# With one gamepad the keyboard is player 1's; with two, player 1 has the first.
		var order := [0, 1] if pads.size() > 1 else [1, 0]
		if swapped:
			order.reverse()
		var given := 2 - devices.count(KEYBOARD)
		for i: int in order:
			if devices[i] == KEYBOARD and not free.is_empty() and given < mini(pads.size(), 2):
				devices[i] = free.pop_front()
				given += 1
	return before != [devices, shared]


static func may_play(player: int, event: InputEvent) -> bool:
	if online_player >= 0:
		return player == online_player
	return shared or devices[player] == _device(event)


## The action a press stands for, or "" if none. Feed it every event, so it knows where the sticks are.
static func read(event: InputEvent) -> StringName:
	if event is InputEventJoypadMotion and not _pushed(event):
		return &""
	for action in ACTIONS:
		if event.is_action_pressed(action):
			last_was_pad = is_pad(event)
			return action
	return &""


## True once per push. A stick has two axes but counts as one, so a diagonal is one step.
static func _pushed(event: InputEventJoypadMotion) -> bool:
	_axes[Vector2i(event.device, event.axis)] = event.axis_value
	var is_stick := event.axis < JOY_AXIS_TRIGGER_LEFT
	var stick := Vector2i(event.device, event.axis / 2 if is_stick else int(event.axis))
	var other: float = _axes.get(Vector2i(event.device, event.axis ^ 1), 0.0) if is_stick else 0.0
	if _tilted.has(stick):
		if maxf(absf(event.axis_value), absf(other)) < STICK_BACK:
			_tilted.erase(stick)
		return false
	if absf(event.axis_value) < STICK_PUSHED:
		return false
	_tilted[stick] = true
	return true


static func _device(event: InputEvent) -> int:
	return event.device if is_pad(event) else KEYBOARD


static func is_pad(event: InputEvent) -> bool:
	return event is InputEventJoypadButton or event is InputEventJoypadMotion


# --- Text ----------------------------------------------------------------------

static func device_name(player: int) -> String:
	if devices[player] == KEYBOARD:
		return "keyboard"
	return "gamepad" if KEYBOARD in devices else "gamepad %d" % (player + 1)


## One or two lines on who plays with what.
static func summary() -> String:
	if online_player >= 0:
		return "Online: you are player %d." % (online_player + 1)
	if not shared:
		return "Player 1: %s   ·   Player 2: %s" % [device_name(0), device_name(1)]
	if always_share:
		return "You share the controls: pass them on after each turn."
	return "No gamepad found: you share the keyboard and pass it on after each turn.\nConnect one or two gamepads to have your own controls."


static func uses_pad(player: int) -> bool:
	return last_was_pad if shared else devices[player] != KEYBOARD


## Name of the key or button for `action`, the way `player` presses it.
static func key(action: StringName, player: int) -> String:
	return name_of(action, uses_pad(player))


static func name_of(action: StringName, pad: bool) -> String:
	for event in InputMap.action_get_events(action):
		if is_pad(event) == pad:
			return event_name(event)
	return "—"


## The four direction keys together: "WASD", or "D-Pad".
static func move_keys(pad: bool) -> String:
	var keys: PackedStringArray = []
	for action: StringName in [&"move_up", &"move_left", &"move_down", &"move_right"]:
		keys.append(name_of(action, pad))
	if pad and Array(keys).all(func(k: String) -> bool: return k.begins_with("D-Pad")):
		return "D-Pad"
	return "".join(keys) if "".join(keys).length() == 4 else "/".join(keys)


static func event_name(event: InputEvent) -> String:
	if event is InputEventKey:
		return OS.get_keycode_string(event.physical_keycode if event.physical_keycode else event.keycode)
	if event is InputEventJoypadButton:
		return BUTTONS.get(event.button_index, "Button %d" % event.button_index)
	if event is InputEventJoypadMotion:
		if event.axis >= JOY_AXIS_TRIGGER_LEFT:
			return "LT" if event.axis == JOY_AXIS_TRIGGER_LEFT else "RT"
		var stick := "L-Stick" if event.axis < JOY_AXIS_RIGHT_X else "R-Stick"
		var ways := ["Left", "Right"] if event.axis % 2 == 0 else ["Up", "Down"]
		return "%s %s" % [stick, ways[1 if event.axis_value > 0.0 else 0]]
	return event.as_text()


## The names the settings kit shows on its buttons.
const BUTTONS := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Back", JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_STICK: "L-Stick Click", JOY_BUTTON_RIGHT_STICK: "R-Stick Click",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "D-Pad Up", JOY_BUTTON_DPAD_DOWN: "D-Pad Down",
	JOY_BUTTON_DPAD_LEFT: "D-Pad Left", JOY_BUTTON_DPAD_RIGHT: "D-Pad Right",
}
