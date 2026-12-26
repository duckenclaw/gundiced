class_name Gate
extends Obstacle
## Blocks its cell like a wall until something stands on a button of its color.
## It never closes on whoever is in it.

var is_open := false
var _tween: Tween


func set_open(open: bool) -> void:
	if open == is_open:
		return
	is_open = open
	if open:
		remove_from_group("occupant")
	else:
		add_to_group("occupant")
	Sfx.named("door", 0.7)
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "modulate:a", 0.25 if open else 1.0, 0.2)
