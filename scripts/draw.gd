class_name Draw
extends BrickContainer

func _ready() -> void:
	Game.draw = self
	super._ready()

func am_hovered(state : bool):
	Game.is_draw_hovered = state
