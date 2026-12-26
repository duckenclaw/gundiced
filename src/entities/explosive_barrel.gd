class_name ExplosiveBarrel
extends Crate
## Pushed and carried like a crate, but anything that would break it sets it off
## in a +. One barrel can set off the next.

const BARREL := preload("res://assets/props/explosive_barrel.png")

var board: Board


func _init() -> void:
	texture = BARREL


func _on_died() -> void:
	super()
	board.explode(cell, Vector2i.ZERO)
