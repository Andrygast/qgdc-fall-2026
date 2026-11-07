extends Node

var hovered_brick_container: BrickContainer = null
var is_draw_hovered : bool = false
var is_stack_hovered : bool = false
var is_hand_hovered : bool = false

var draw: BrickContainer
var hand: BrickContainer
var stack: BrickContainer

var money: int:
	set(val):
		var new_money = max(0, val)
		if new_money != money:
			money_changed.emit(money)
			money = new_money
	get:
		return money

var round_num : int = 1
@onready var current_goal : int = 10
var stack_height : int

signal round_end
signal round_start
signal money_changed(new_money: int)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	round_start.emit()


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

func check_round_end():
	if stack_height >= current_goal:
		round_end.emit()
		money += 4
		if stack_height == current_goal:
			money += 3
