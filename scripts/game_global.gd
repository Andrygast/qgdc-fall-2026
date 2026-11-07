extends Node

var hovered_brick_container: BrickContainer = null
var is_draw_hovered : bool = false
var is_stack_hovered : bool = false
var is_hand_hovered : bool = false

var draw: BrickContainer
var hand: BrickContainer
var stack: BrickContainer

var money: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_hand_hovered == true:
		hovered_brick_container = hand
	elif is_stack_hovered == true:
		hovered_brick_container = stack
	elif is_draw_hovered == true:
		hovered_brick_container = draw
	else:
		hovered_brick_container = null
