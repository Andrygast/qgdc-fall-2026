extends VBoxContainer
class_name BrickContainer

var bricklist : Array[Brick] = []
@export var area : Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(area)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if area.get_rect().has_point(get_global_mouse_position()):
		am_hovered(true)
		print("mouse in ", self)
	else:
		am_hovered(false)
		print("mouse out ", self)

func am_hovered(state : bool):
	pass
