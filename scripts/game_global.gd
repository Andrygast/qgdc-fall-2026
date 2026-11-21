extends Node

var hud: HUD

var draw: Draw
var hand: Hand
var stack: Stack
var discard: Discard
var shop: Shop
var descriptor: BrickDescription
var audiomanager: AudioManager
var endscreen : EndScreen

var goal_line: GoalLine

signal money_changed(new_money: int)
var money: int = 0:
	set(val):
		var new_money = max(0, val)
		if new_money != money:
			money = new_money
			money_changed.emit(money)
			play_sound("buy")
	get:
		return money

var round_number: int = 0
var winning_round: int = 16
var turn_number: int = 0
var game_started: bool = false
var goal: int = 13
var goal_progression: Array[int] = [0, 1, 2, 3, 3, 4, 4, 5, 5]

const ROUND_END_MONEY: int = 4
const HIT_GOAL_MONEY: int = 3

signal game_reset()
signal game_start()
signal round_start()
signal round_end()
signal game_win()
signal game_lose()

const BRICK: PackedScene = preload("uid://cf50851oyxqs3")
const UNIT_SIZE: int = 32
const HAND_SIZE: int = 5
var hovered_brick_container: BrickContainer = null
var hovered_brick :Brick = null
var hovered_consumable :Consumable = null
var selected_consumable :Consumable = null

var game_speed : float = 0
var speed_mod : float = 1.0

func _ready() -> void:
	reset_game()
	await get_tree().process_frame
	start_game()

func restart_game():
	get_tree().reload_current_scene()
	await get_tree().process_frame
	
	reset_game()
	await get_tree().process_frame
	start_game()

func reset_game():
	round_number = 0
	turn_number = 0
	goal = 13
	money = 0
	game_started = false
	game_reset.emit()

func start_game():
	game_start.emit()
	game_started = true
	
	var n_brick: BrickStat = BrickLibrary.get_stat("n_brick")
	
	# add default cards
	for i in range(1):
		var one_brick: Brick = BRICK.instantiate()
		one_brick.set_base_stat(n_brick.duplicate().set_height(1))
		draw.add(one_brick.permanent())
	
	for i in range(3):
		var two_brick: Brick = BRICK.instantiate()
		two_brick.set_base_stat(n_brick.duplicate().set_height(2))
		draw.add(two_brick.permanent())
	
	var three_brick: Brick = BRICK.instantiate()
	three_brick.set_base_stat(n_brick.duplicate().set_height(3))
	draw.add(three_brick.permanent())
	
	draw.add(BrickLibrary.generate_brick_from_name("seeker_brick").permanent())
	draw.add(BrickLibrary.generate_brick_from_name("flywheel_brick").permanent())
	draw.add(BrickLibrary.generate_brick_from_name("adder_brick").permanent())
	
	new_round()

func new_round():
	if round_number <= len(goal_progression) -1:
		goal += goal_progression[round_number]
	else:
		goal = int(goal * 1.125)
	
	round_number += 1
	print("next round")
	
	stack.reset_effects()
	
	# reset all curr_stats
	for brick in draw.bricklist:
		brick.set_curr_stat(brick.base_stat.duplicate())
	
	var round_hand_size = HAND_SIZE
	
	turn_number = 0
	
	for brick in draw.bricklist:
		if brick.curr_stat.innate:
			await brick.spawn_particle("innate", "innate!")
			draw_specific(brick)
			round_hand_size -= 1
	
	for i in range(round_hand_size):
		if i < 0: break
		await draw_brick()
	
	draw.set_io(false, false)
	hand.set_io(false, true)
	stack.set_io(true, false)
	
	round_start.emit()
	
	if check_loss():
		lose_game()
	

func play_top_of_deck() -> bool:
	if draw.length() == 0: return false
	stack.add(draw.bricklist.pick_random())
	return true

func draw_specific(brick: Brick):
	if brick.curr_stat.plays_auto:
		await brick.spawn_particle("auto-play", "auto-play!")
		await stack.add(brick)
	else:
		play_sound("draw")
		hand.add(brick)
		for draw_effect in brick.curr_stat.on_draw:
			await EffectParser.parse_effect(brick, draw_effect)
	
	await get_tree().create_timer(0.2).timeout


func draw_brick() -> bool:
	if draw.length() == 0: return false
	
	var brick = draw.bricklist.pick_random()
	await draw_specific(brick)
	
	return true

# GAME
	# ROUND
		# TURN
			# PLACE
		# END OF TURN
			# STACK PHASE (TOP TO BOTTOM)
			# HAND PHASE (TOP TO BOTTOM)
			# WAIT TURN (BOTTOM TO TOP)
			# BRICK PLACED ABOVE (BOTTOM TO TOP)

func start_turn(brick: Brick):
	
	turn_number += 1
	
	brick.turn_number_placed = turn_number
	
	hand.set_io(false, false)
	stack.set_io(false, false)
	
	await get_tree().create_timer(0.2).timeout
	
	# now trigger le effects
	for effect in brick.curr_stat.on_place:
		await EffectParser.parse_effect(brick, effect)
		await get_tree().create_timer(Delay.PLACE).timeout
	
	for i in range(len(stack.bricklist)-1):
		if i<0: break
		var stack_brick = stack.bricklist[i]
		for stack_phase_effect in stack_brick.curr_stat.on_stack_phase:
			EffectParser.parse_effect(stack_brick, stack_phase_effect)
			await get_tree().create_timer(Delay.STACK_PHASE).timeout
		
		if stack_brick.curr_stat.is_charge_source or stack_brick.curr_stat.is_charged:
			EffectParser.parse_effect(stack_brick, "charge 1")
			await get_tree().create_timer(Delay.STACK_PHASE).timeout
	
	for hand_brick in hand.bricklist:
		for hand_phase_effect in hand_brick.curr_stat.on_hand_phase:
			EffectParser.parse_effect(hand_brick, hand_phase_effect)
			await get_tree().create_timer(Delay.HAND_PHASE).timeout
	
	# #turns, #effect
	for i in range(len(stack.bricklist)-1):
		if i<0: break
		var stack_brick = stack.bricklist[i]
		for turn_wait_args: String in stack_brick.curr_stat.on_turn_wait:
			var args = turn_wait_args.split(",", true)
			var turn_wait = int(args[0])
			var turn_wait_effect = args[1]
			if turn_number - stack_brick.turn_number_placed == turn_wait:
				EffectParser.parse_effect(stack_brick, turn_wait_effect)
				await get_tree().create_timer(Delay.TURN_WAIT).timeout
	
	#-brick-name, #relative position, #total_height_above, #-effect, #brick-effect
	for i in range(len(stack.bricklist)-1):
		if i<0: break
		var stack_brick: Brick = stack.bricklist[i]
		for brick_placed_above_args in stack_brick.curr_stat.on_brick_placed_above:
			var args = brick_placed_above_args.split(",", true)
			var brick_name = args[0]
			var rel_position = EffectParser.parse_num_expression(stack_brick, args[1])
			var total_height_above = EffectParser.parse_num_expression(stack_brick, args[2])
			var brick_effect = args[3]
			var brick_placed_above_effect = args[4]
			
			print(brick_placed_above_args, rel_position, int(rel_position), len(stack.bricklist)-1-i)
			
			if (args[0] == "" or brick_name == brick.curr_stat.name) and \
				(args[1] == "" or int(rel_position) == len(stack.bricklist)-1-i) and \
				(args[2] == "" or int(total_height_above) == stack.height_above(i)):
					
				if brick_effect != "": 				EffectParser.parse_effect(stack_brick, brick_effect)
				if brick_placed_above_effect != "": EffectParser.parse_effect(brick, brick_placed_above_effect)
				await get_tree().create_timer(Delay.BRICK_PLACED_ABOVE).timeout
	
	if stack.height() >= goal:
		end_round()
	else:
		if check_loss():
			lose_game()
		if brick.curr_stat.no_draw:
			await brick.spawn_particle("draw", "no draw!")
		else:
			await draw_brick()
		
		if seek_quantity == 0:
			draw.set_io(false, false)
			hand.set_io(false, true)
			stack.set_io(true, false)

func check_loss() -> bool:
	if draw.height() == 0 and hand.height() == 0:
		return true
	
	for i : Brick in hand.bricklist:
		if not i.base_stat.unplayable: return false
	
	return true

func end_round():
	print("round won")
	
	if round_number == winning_round:
		win_game()
		return
	
	round_end.emit()
	
	for stack_brick in stack.bricklist:
		for round_end_effect in stack_brick.curr_stat.on_round_end:
			EffectParser.parse_effect(stack_brick, round_end_effect)
			await get_tree().create_timer(Delay.ROUND_END).timeout
	
	money += ROUND_END_MONEY
	await spawn_particle("money", "won +4$", goal_line.global_position + goal_line.size/4 + Vector2.UP*32)
	await get_tree().create_timer(Delay.ROUND_END).timeout
	
	if stack.height() == goal:
		money += HIT_GOAL_MONEY
		await spawn_particle("money", "perfect! +3$", goal_line.global_position + goal_line.size/3 + Vector2.UP*32)
	await get_tree().create_timer(Delay.ROUND_END).timeout
	
	await reset_deck()
	
	await get_tree().create_timer(1.0).timeout
	
	shop.open()

func reset_deck():
	for i in range(-1, -1, -1):
		print("it whent itn")
	
	# return all hand bricks to draw pile
	for i in range(len(hand.bricklist)-1, -1, -1):
		var hand_brick = hand.bricklist[i]
		if hand_brick.belongs_to_deck:
			hand_brick.add_to(draw)
			play_sound("draw")
		else:
			hand_brick.delete()
		await get_tree().create_timer(0.1).timeout
	
	# return all stack bricks to draw pile
	for i in range(len(stack.bricklist)-1, -1, -1):
		var stack_brick = stack.bricklist[i]
		if stack_brick.belongs_to_deck:
			stack_brick.add_to(draw)
			play_sound("draw")
		else:
			stack_brick.delete()
		await get_tree().create_timer(0.1).timeout
	
	# return all discard bricks to draw pile
	for i in range(len(discard.bricklist)-1, -1, -1):
		var discard_brick = discard.bricklist[i]
		if discard_brick.belongs_to_deck:
			discard_brick.add_to(draw)
			play_sound("draw")
		else:
			discard_brick.delete()
		await get_tree().create_timer(0.1).timeout
	
	#for brick in draw.bricklist:
		#brick.set_curr_stat(brick.base_stat.duplicate())
	
	for i in range(len(draw.bricklist)-1, -1, -1):
		var deck_brick = draw.bricklist[i]
		if deck_brick.belongs_to_deck:
			deck_brick.set_curr_stat(null)
		else:
			deck_brick.delete()
		#await get_tree().create_timer(0.1).timeout
	

func win_game():
	game_win.emit()
	endscreen.win()

func lose_game():
	print("gameover")
	game_lose.emit()
	endscreen.visible = true
	endscreen.lose()

var seek_quantity: int = 0

func seek(num: int):
	if draw.length() <= 0:
		seek_quantity = 0
		return
	seek_quantity = num
	draw.set_io(false, true)
	hand.set_io(true, false)
	stack.set_io(false, false)

func reduce_seek():
	if seek_quantity <= 0: return
	seek_quantity -= 1
	if draw.length() <= 0 or seek_quantity <= 0:
		draw.set_io(false, false) 
		hand.set_io(false, true)
		stack.set_io(true, false)

const PARTICLE = preload("uid://c6g40ahjix7o1")

func spawn_particle(type:String, text:String, position:Vector2):
	var particle: Particle = PARTICLE.instantiate()
	Game.hud.add_child(particle)
	particle.set_text(text)
	
	Game.hud.screenshake(0.1)
	
	match type:
		"height":
			particle.set_color(Color.GREEN)
		"money":
			particle.set_color(Color.DARK_GOLDENROD)
		"break":
			particle.set_font_scale(0.5)
			particle.set_color(Color.RED)
		"draw":
			particle.set_color(Color.BLUE)
		"charge":
			particle.set_color(Color.GOLD)
		"copy":
			particle.set_color(Color.HOT_PINK)
		_:
			particle.set_color(Color.PURPLE)
	
	particle.global_position = position
	
	await get_tree().create_timer(0.4).timeout

func play_sound(type : String):
	match type:
		"break":
			audiomanager.breakaudio.play()
		"place":
			audiomanager.placeaudio.play()
		"draw":
			audiomanager.drawaudio.play()
		"charge":
			audiomanager.chargeaudio.play()
		"explode":
			audiomanager.explodeaudio.play()
		"create":
			audiomanager.createaudio.play()
		"buy":
			audiomanager.buyaudio.play()

##Call to update gamespeed, add value to modify the speed multiplier by that amount, -1 sets modifier to 0.
func mod_game_spd(val : float = 0.0):
	if val == -1:
		speed_mod = 1.0
	else:
		speed_mod += val
	
	Engine.time_scale = (1.0 + game_speed) * speed_mod
