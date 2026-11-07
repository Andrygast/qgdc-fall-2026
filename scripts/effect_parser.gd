extends Node
class_name EffectParser

# effects are of the syntax:
# effect args
static func parse_effect(brick: Brick, input: String):
	var splitted = input.split(" ", false, 2)
	var effect: String = splitted[0]
	var args: String = splitted[1]
	
	var brick_arg: BrickStat = parse_brick(brick, args)
	var num_arg: int = parse_num_expression(brick, args)
	
	match effect:
		"set_height": #num
			brick.base_stat.height = num_arg
		"add_height": #num
			brick.base_stat.height += num_arg
		"mul_height": #num
			brick.base_stat.height *= num_arg
		
		"add_money": #num
			Game.money = max(Game.money + num_arg, 0)
		
		"break":
			brick.break()
		"break_above": #num
			var index = Game.stack.bricklist.find(brick)
			for i in range(index + num_arg, index, -1): # start at up, go down
				Game.stack.bricklist[i].break()
		"break_below": #num
			var index = Game.stack.bricklist.find(brick)
			for i in range(index -1, index - num_arg, -1): # start at up, go down
				Game.stack.bricklist[i].break()
		"break_random_hand": #num
			var random_brick: Brick = Game.hand.bricklist.pick_random() as Brick
			random_brick.break()
		"break_random_draw": #num
			var random_brick: Brick = Game.draw.bricklist.pick_random() as Brick
			random_brick.break()
		"del_random_draw": #num
			var random_brick: Brick = Game.draw.bricklist.pick_random() as Brick
			random_brick.discard()
			
		"charge": #num
			pass
		
		"jump": #pos
			pass
		
		"draw": #num
			Game.draw_card()
		"select": #num
			pass
		"add_to_hand": #id
			Game.stack.bricklist.append(Game.make_brick(brick_arg))
		"add_to_draw": #id
			Game.draw.bricklist.append(Game.make_brick(brick_arg))
		
		"play_top_of_deck": #id
			pass
		
		"copy": #id
			pass
		"copy_at": #pos
			pass
		"copy_height": #pos
			pass
		
		_:
			printerr("unknown effect: ", effect)
	
	#input_as_num = parse_expression(input)
	# number arguments
	#if event == "copy_all":
		
static func parse_brick(brick: Brick, args: String):
	match args:
		"random":
			return BrickLibrary.library.keys().pick_random() # Game.all_bricks.iterate for a random
		"copy":
			return brick.base_stat
		"mode":
			return "" # Game.Stack.iterate for most common


const NUM_REFERENCES = [
	"height",
	"stack_height",
	"stack_count",
	
	"draw_height",
	"draw_count",
		
	"money",
	"curr",
	"top",
	"bottom",
	
	"bricks_placed",
	
	"random_portal",
]

static func parse_num_expression(brick: Brick, args: String) -> int:
	var parsed = args
	
	for num_reference in NUM_REFERENCES:
		if not num_reference in parsed: continue
		parsed = parsed.replace(num_reference, str(parse_num_reference(brick, num_reference)))
	
	var expression := Expression.new()
	var error = expression.parse(parsed)
	print("brick %s expression %s parsed to %s returned error %s" % [brick.base_stat.name, args, parsed, error])
	if error != OK:
		printerr("brick %s expression %s parsed to %s returned error %s" % [brick.base_stat.name, args, parsed, error])
		return 0
	
	return expression.execute()
	

static func parse_num_reference(brick: Brick, args: String) -> int:
	match args:
		"height":
			return brick.base_stat.height
		"stack_height":
			var height = 0
			for b in Game.stack.bricklist: height += b.base_stat.height
			return height
			#return Game.stack.bricklist.reduce(func(accum, b): return accum + b.base_stat.height, 0))
		"stack_count":
			return len(Game.stack.bricklist)
		
		"draw_height":
			var height = 0
			for b in Game.draw.bricklist: height += b.base_stat.height
			return height
		"draw_count":
			return len(Game.draw.bricklist)
			
		"money":
			return Game.money
		"curr":
			return Game.stack.bricklist.find(brick)
		"top":
			return len(Game.stack) - 1
		"bottom":
			return 0
		
		"bricks_placed":
			return Game.total_bricks_placed
		
		"random_portal":
			return parse_num_expression(brick, "top")
		
		_:
			printerr("invalid parse num reference: ", args)
			return 0
	
	
