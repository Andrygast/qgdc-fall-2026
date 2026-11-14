extends Node

# effects are of the syntax:
# effect num_arg/brick_arg container
func parse_effect(brick: Brick, input: String):
	var splitted = input.split(" ", false, 2)
	var effect: String = splitted[0]
	var arg_1: String = splitted[1] if len(splitted) >= 2 else ""
	var arg_2: String = splitted[2] if len(splitted) >= 3 else ""
	
	var brick_arg = parse_brick(brick, arg_1) # a BrickStat or StringID
	var num_arg = parse_num_expression(brick, arg_1) # a float or int
	if fmod(num_arg, 1.0) == 0: num_arg = int(num_arg)
	var container_arg: BrickContainer = parse_container(brick, arg_2) # a BrickContainer
	
	match effect:
		"set_height": #num
			brick.height = num_arg
			await brick.spawn_particle("height", str(num_arg))
		"add_height": #num
			brick.height += num_arg
			await brick.spawn_particle("height", "+" + str(num_arg))
		"mul_height": #num
			brick.height *= num_arg
			await brick.spawn_particle("height", "x" + str(num_arg))
		
		"add_money": #num
			Game.money = Game.money + num_arg
			if num_arg > 0: await brick.spawn_particle("money", "+" + str(num_arg))
			else: await brick.spawn_particle("money", str(num_arg))
		
		"break":
			await brick.break_brick()
		"break_above": #num
			for i in range(num_arg): # start at up, go down
				var index = Game.stack.bricklist.find(brick)
				if index + 1 >= Game.stack.length(): break
				if Game.stack.bricklist[index+1].curr_stat.is_unbreakable: break
				await Game.stack.bricklist[index+1].break_brick()
		"break_below": #num
			for i in range(num_arg):
				var index = Game.stack.bricklist.find(brick)
				if index-1 < 0: break
				await Game.stack.bricklist[index-1].break_brick()
				if Game.stack.bricklist[index-1].curr_stat.is_unbreakable: break
		
		"break_random": #num #container
			for i in range(num_arg):
				var random_brick: Brick = container_arg.bricklist.pick_random() as Brick
				if random_brick: await random_brick.break_brick()
		
		"del_random": #num #container
			for i in range(num_arg):
				var random_brick: Brick = container_arg.bricklist.pick_random() as Brick
				if random_brick:
					await random_brick.discard()
		
		"break_random_transform": #id #container
			if len(container_arg.bricklist) > 0:
				var random_brick: Brick = container_arg.bricklist.pick_random() as Brick
				if random_brick:
					await random_brick.break_brick()
					var new_brick: Brick = container_arg.create(brick_arg)
					await new_brick.spawn_particle("transform", "transform!")
		
		"del_random_transform": #id #container
			if len(container_arg.bricklist) > 0:
				var random_brick: Brick = container_arg.bricklist.pick_random() as Brick
				if random_brick:
					await random_brick.discard()
					var new_brick: Brick = container_arg.create(brick_arg)
					await new_brick.spawn_particle("transform", "transform!")
		
		"charge": #num
			if brick.curr_stat.is_charged or brick.curr_stat.is_charge_source:
				#await brick.spawn_particle("charge", "charge_source")
				var index = Game.stack.bricklist.find(brick)
				for i in range(index - num_arg, index + num_arg+1):
					await Game.stack.bricklist[i].charge()
				
		
		"jump": #pos
			brick.stored_container.set_index(brick, num_arg)
			await brick.spawn_particle("jump", "jump!")
		
		"draw": #num
			if Game.draw.length() > 0:
				await Game.draw_brick()
				await brick.spawn_particle("draw", "draw x%s" % num_arg)
			else:
				await brick.spawn_particle("draw", "draw empty")
		"seek": #num
			Game.seek(num_arg)
			await brick.spawn_particle("seek", "seek")
		"add_brick": #id #container
			container_arg.create(brick_arg)
			await brick.spawn_particle("draw", "new!")
		
		"play_top_of_deck": # num
			for i in range(num_arg):
				if Game.play_top_of_deck():
					await brick.spawn_particle("draw", "play from deck")
				else:
					await brick.spawn_particle("draw", "draw empty")
		
		"copy": #id
			if brick_arg is String:
				var newstat = BrickLibrary.library[brick_arg].duplicate()
				if newstat.height == 0: newstat.height = randi_range(newstat.min_height, newstat.max_height)
				brick.set_curr_stat(newstat)
				await brick.spawn_particle("copy", brick_arg)
				for place_effect in brick.curr_stat.on_place: await EffectParser.parse_effect(brick, place_effect)
			elif brick_arg is BrickStat:
				brick.set_curr_stat(brick_arg.duplicate())
				await brick.spawn_particle("copy", brick_arg)
				for place_effect in brick.curr_stat.on_place: await EffectParser.parse_effect(brick, place_effect)
			else:
				printerr("copied something not a string or brickstat")
		"copy_at": #pos
			if len(Game.stack.bricklist) > 0:
				brick.set_curr_stat(Game.stack.bricklist[num_arg].curr_stat.duplicate())
				await brick.spawn_particle("copy", "copy!")
				for place_effect in brick.curr_stat.on_place: await EffectParser.parse_effect(brick, place_effect)
		"copy_height": #pos
			if len(Game.stack.bricklist) > 0:
				brick.height = Game.stack.bricklist[num_arg].height
				await brick.spawn_particle("height", "copy")
		
		"toggle_placed_at_bottom":
			Game.stack.next_placed_at_bottom = true
		"height_buff":
			Game.stack.add_height_buff(num_arg, brick.height)
			#await brick.spawn_particle("height", "height buff")
		"factor_b":
			if Game.stack.length() >= 2:
				if Game.stack.undertop().curr_stat.name == "factor_brick":
					brick.height = Game.stack.bot().height * Game.stack.undertop().base_stat.height
					await brick.spawn_particle("height", str(Game.stack.bot().height)+"x"+str(Game.stack.undertop().base_stat.height))
				else:
					brick.height = Game.stack.bot().height * Game.stack.undertop().height
					await brick.spawn_particle("height", str(Game.stack.bot().height)+"x"+str(Game.stack.undertop().height))
		"multiplier_b":
			# multiply by the first n-brick below it
			var index = Game.stack.bricklist.find(brick)
			for i in range(index -1, -1, -1):
				if i < 0: break
				if Game.stack.bricklist[i].curr_stat.name == "n_brick":
					brick.height *= Game.stack.bricklist[i].height
					await brick.spawn_particle("height", "x"+str(Game.stack.bricklist[i].height))
					break
		"shifter_b":
			var index = Game.stack.bricklist.find(brick)
			if randf() > 0.5: brick.stored_container.set_index(brick, index+1)
			else: brick.stored_container.set_index(brick, index-1)
			await brick.spawn_particle("jump", "jump!")
		"claw_b":
			print("claw buff", num_arg)
			Game.stack.claw_buff = num_arg
		"same_add":
			for draw_brick: Brick in Game.draw.bricklist:
				if draw_brick.curr_stat.name == brick.name:
					draw_brick.height += brick.height
					await draw_brick.spawn_particle("height", str(num_arg))
		"mode_add":
			var mode: String = Game.stack.mode()
			for stack_brick: Brick in Game.stack.bricklist:
				if stack_brick.curr_stat.name == mode:
					stack_brick.height += num_arg
					await stack_brick.spawn_particle("height", str(num_arg))
		"godot_b":
			if randf() > 0.5:
				brick.height += num_arg
				brick.base_stat.height += num_arg
				await brick.spawn_particle("special", str(num_arg))
		"unity_mod":
			for stack_brick: Brick in Game.stack.bricklist:
				if stack_brick.curr_stat.name == "unity_brick":
					stack_brick.height += num_arg
					await stack_brick.spawn_particle("height", str(num_arg))
		"portal_b":
			var index = Game.stack.bricklist.find(brick)
			if len(Game.stack.bricklist) >= index + 1:
				var brick_on_top: Brick = Game.stack.bricklist[index + 1]
				
				if brick_on_top.height > brick.height: return
				
				var portal_indices = Game.stack.get_indices("portal_brick")
				if index != portal_indices[-1]: return
				
				portal_indices.erase(index)
				
				if len(portal_indices) > 0:
					var warp_index = portal_indices.pick_random()
					Game.stack.set_index(brick_on_top, warp_index)
					await brick_on_top.spawn_particle("portal", "warp " + str(warp_index))
		
		_:
			printerr("unknown effect: ", effect)
	
	#await get_tree().create_timer(0.1).timeout
	
	#input_as_num = parse_expression(input)
	# number arguments
	#if event == "copy_all":

func parse_container(_brick: Brick, args: String) -> BrickContainer:
	match args:
		"draw":
			return Game.draw
		"hand":
			return Game.hand
		"discard":
			return Game.discard
		"stack":
			return Game.stack
		_:
			return Game.stack 

func parse_brick(brick: Brick, args: String):
	match args:
		"random":
			return BrickLibrary.library.keys().pick_random() # Game.all_bricks.iterate for a random
		"copy":
			return brick.curr_stat
		"mode":
			return Game.stack.mode() # Game.Stack.iterate for most common
		_:
			return args


const NUM_REFERENCES = [
	"evil_stack_count",
	"stack_height",
	"stack_count",
	
	"draw_height",
	"draw_count",
		
	"height",
	"money",
	"curr",
	"undertop",
	"top",
	"bottom",
	
	"bricks_placed",
	
	"random_portal",
]

func parse_num_expression(brick: Brick, args: String) -> float:
	var parsed = args
	
	for num_reference in NUM_REFERENCES:
		if not num_reference in parsed: continue
		parsed = parsed.replace(num_reference, str(parse_num_reference(brick, num_reference)))
	
	var expression := Expression.new()
	var error = expression.parse(parsed)
	print("brick %s expression %s parsed to %s returned error %s" % [brick.curr_stat.name, args, parsed, error])
	if error != OK:
		printerr("brick %s expression %s parsed to %s returned error %s" % [brick.curr_stat.name, args, parsed, error])
		return 0
	
	var result = expression.execute([], null, false)
	if expression.has_execute_failed():
		printerr("brick %s expression %s parsed to %s failed to parse" % [brick.curr_stat.name, args, parsed])
		return 0
	
	if result == null: return -1
	return result
	

func parse_num_reference(brick: Brick, args: String) -> int:
	match args:
		"height": return brick.curr_stat.height
		"stack_height": return Game.stack.height()
		"stack_count": return Game.stack.length()
		
		"draw_height": return Game.draw.height()
		"draw_count": return Game.draw.length()
			
		"money": return Game.money
		"curr": return Game.stack.bricklist.find(brick)
		"undertop": return Game.stack.length() - 2 if Game.stack.length() >= 2 else Game.stack.length()-1
		"top": return Game.stack.length() - 1
		"bottom": return 0
		
		"bricks_placed": return Game.turn_number - brick.turn_number_placed
		
		"evil_stack_count": return Game.stack.get_rarity_height(BrickStat.Rarity.Evil)
		
		_:
			printerr("invalid parse num reference: ", args)
			return 0
	
	
