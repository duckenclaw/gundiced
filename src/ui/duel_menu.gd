class_name DuelMenu
extends CanvasLayer
## Opened during a duel: go on, options, or leave. The board waits by itself, since
## nobody can act while it is open.

signal left
## Online, the host can choose another level without losing the other player.
signal pick_level

var can_pick := false

var _choices: PanelContainer
var _options: OptionsPanel
var _continue: Button


func _ready() -> void:
	layer = 20
	hide()
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_choices = PanelContainer.new()
	_choices.add_theme_stylebox_override("panel", Hud.box(Hud.BG_SOLID, Color(0.55, 0.36, 0.2), 28))
	center.add_child(_choices)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	_choices.add_child(col)
	_continue = Hud.button(col, "Continue", 320)
	_continue.pressed.connect(hide)
	Hud.button(col, "Options and keys", 320).pressed.connect(func() -> void:
		_choices.hide()
		_options.open())
	if can_pick:
		Hud.button(col, "Pick another level", 320).pressed.connect(func() -> void: pick_level.emit())
	Hud.button(col, "Leave the duel", 320).pressed.connect(func() -> void: left.emit())
	_options = OptionsPanel.new()
	_options.hide()
	center.add_child(_options)
	_options.closed.connect(open)


func open() -> void:
	show()
	_choices.show()
	_continue.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and _choices.visible and (event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		hide()
