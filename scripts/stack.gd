class_name Stack
extends BrickContainer

func _enter_tree() -> void:
	Game.stack = self

func add(brick: Brick):
	super.add(brick)
	move_child(brick, 0)
	
	print("brick placed on stack")
	
	Game.start_turn(brick)
	


@export var scroll_speed: float = 64.0
@export var smooth_speed: float = 15.0
@onready var target_y: float = position.y
@onready var ground: Panel = $"../Ground"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				target_y -= scroll_speed
				
			MOUSE_BUTTON_WHEEL_DOWN:
				target_y += scroll_speed
		print(target_y)
		target_y = clampf(target_y, 0, 1000)

func _process(delta: float) -> void:
	super._process(delta)
	position.y = lerp(position.y, target_y, smooth_speed * delta)
	ground.position.y = 1016 + position.y
