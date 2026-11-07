class_name Stack
extends BrickContainer

func _ready() -> void:
	Game.stack = self
	super._ready()

func am_hovered(state : bool):
	Game.is_stack_hovered = state
