class_name Stack
extends BrickContainer

var next_placed_at_bottom: bool = false

var height_buff = []

var claw_buff = 0

func _enter_tree() -> void:
	Game.stack = self

func reset_effects():
	claw_buff = 0
	height_buff.clear()

func add_height_buff(turns: int, height: int):
	for i in range(turns):
		if len(height_buff) >= i + 1:
			height_buff[i] += height
		else:
			height_buff.append(height)

var PLACE_TRAUMA: float = 0.3

func add(brick: Brick):
	super.add(brick)
	if not brick.curr_stat.placed_at_bottom and not next_placed_at_bottom: 
		move_child(brick, 0)
	else: 
		bricklist.pop_at(bricklist.find(brick))
		bricklist.insert(0, brick)
	next_placed_at_bottom = false
	
	Game.play_sound("place")
	Game.hud.screenshake(PLACE_TRAUMA)
	
	Game.start_turn(brick)
	
	if len(height_buff) > 0:
		await get_tree().process_frame # wait one frame for the brick to go in the right place
		var buff = height_buff.pop_front()
		brick.height += buff
		await brick.spawn_particle("height", str(buff))
	
	if claw_buff > 0 and brick.curr_stat.name == "claw_brick":
		await get_tree().process_frame # wait one frame for the brick to go in the right place
		brick.height += claw_buff
		await brick.spawn_particle("height", str(claw_buff))

func mode() -> String:
	if bricklist.is_empty(): return ""
	
	var counts: Dictionary[String, int] = {}
	var most_common: String = bricklist[0].curr_stat.name
	var max_count = 0
	
	for brick in bricklist:
		var b_name: String = brick.curr_stat.name
		if counts.has(b_name): counts[b_name] += 1
		else: counts[b_name] = 1
			
		if counts[b_name] > max_count:
			max_count = counts[b_name]
			most_common = b_name
			
	return most_common

func get_indices(name: String) -> Array[int]:
	var result: Array[int] = []
	for i in range(len(bricklist)):
		if bricklist[i].curr_stat.name == name:
			result.append(i)
	return result

@export var scroll_speed: float = 64.0
@export var smooth_speed: float = 15.0
@onready var target_y: float = 0
@onready var ground: Panel = $"../Ground"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				target_y += scroll_speed
				
			MOUSE_BUTTON_WHEEL_DOWN:
				target_y -= scroll_speed
		target_y = max(0, target_y)
		

func _process(delta: float) -> void:
	super._process(delta)
	position.y = lerp(position.y, target_y-size.y + 1080 - 64, smooth_speed * delta)
	ground.position.y = 1016 + position.y - (-size.y + 1080 - 64 )


func _on_rtb_button_pressed() -> void:
	target_y = 0
