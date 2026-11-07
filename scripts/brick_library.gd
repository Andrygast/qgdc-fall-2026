extends Node

var library: Dictionary[String, BrickStat] = {}

func add_brick(b_stat: BrickStat):
	library[b_stat.name] = b_stat

"name"
"description"
"height"
"rarity"
"min_height"
"max_height"

"is_charged"
"is_charge_source"
"is_unbreakable"
"is_metal"
"is_natural"
"innate"
"plays_automatically"
"placed_at_bottom"
"no_draw"
"unplayable"
"is_immovable"

# EFFECTS
"on_round_start"
"on_place"
"on_stack_phase"
"on_hand_phase"

# #-brick-name, #relative position, #total_height_above, #-effect #brick-effect
"on_brick_placed_above"
# #turns, #effect
"on_turn_wait"
"on_round_end"
"on_broken"
"on_charged"

func _enter_tree() -> void:
	add_brick(BrickStat.init({"name": "n_brick", "on_broken":["add_money 1"], "rarity":"common", "max_height":4}))
	add_brick(BrickStat.init({"name": "loop_brick", "on_place":["copy top"]}))
	add_brick(BrickStat.init({"name": "accumulator_brick", "on_hand_phase":["add_height 1"]}))
	add_brick(BrickStat.init({"name": "tree_brick", "on_stack_phase":["add_height 1"]}))
	add_brick(BrickStat.init({"name": "compression_brick", "on_place":["mul_height 2"], "on_brick_placed_above":[",height,,mul_height 0.5"]}))
	add_brick(BrickStat.init({"name": "brick_breaker", "on_place":[",height,,mul_height 0.5"]}))
	
	
	#	, "add_height money"
	#var brick: Brick = Brick.new()
	#brick.base_stat = library["n_brick"]
	#
	#print("money: ", Game.money)
	#print("height: ", brick.base_stat.height)
	#for effect in brick.base_stat.on_broken:
		#print(effect)
		#EffectParser.parse_effect(brick, effect)
	#print("money: ", Game.money)
	#print("height: ", brick.base_stat.height)
	
	
