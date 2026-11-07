class_name Hand
extends BrickContainer

func _ready() -> void:
	Game.hand = self
	super._ready()

func am_hovered(state : bool):
	Game.is_hand_hovered = state
