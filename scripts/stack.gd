class_name Stack
extends BrickContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_container_mouse_exited() -> void:
	pass # Replace with function body.


func _on_container_mouse_entered() -> void:
	Game.hovered_brick_container = self
