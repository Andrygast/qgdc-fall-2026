class_name Stack
extends BrickContainer

func _enter_tree() -> void:
	Game.stack = self

func add(brick: Brick):
	super.add(brick)
	move_child(brick, 0)
	
	print("brick placed on stack")
	
	await get_tree().create_timer(0.2).timeout
	
	# now trigger le effects
	for effect in brick.base_stat.on_place:
		await EffectParser.parse_effect(brick, effect)
	
	
	Game.end_turn(brick)
