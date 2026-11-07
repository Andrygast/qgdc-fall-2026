extends Node

var library: Dictionary[String, BrickStat] = {}

func add_brick(b_stat: BrickStat):
	library[b_stat.name] = b_stat

# PARAMETERS
"name"
"description"
"height"
"rarity"
"min_height"
"max_height"

# FLAGS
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

# TRIGGERS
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

# EFFECTS
'''
NUMERICAL REFERENCES, +-#:
	[ ] height
	[ ] stack_height
	[ ] stack_count
	
	[ ] draw_height
	[ ] draw_count
	
	[ ] money
	
	[ ] curr
	[ ] top
	[ ] bottom
	
	[ ] bricks_placed
	
	[ ] random_portal (excluding current position)
	
	[ ] evil_stack_count # for mastermind
'''

'''
BRICK REFERENCES
	[ ] random
	[ ] copy
	[ ] mode
'''

'''
EFFECTS:
	[ ] set_height #
	[ ] add_height #
	[ ] mul_height #
    
	[ ] add_money #

	[ ] break
	[ ] break_above #
	[ ] break_below #
	[ ] break_random_hand #cards
	[ ] break_random_draw #cards
	[ ] del_random_draw #cards

	[ ] charge # (radius)
	
	[ ] jump to position #
	
	[ ] draw #
	[ ] select #
	[ ] add_to_hand "id"
	[ ] add_to_draw "id"
	
	[ ] play top of deck
	
	[ ] copy "id"
	[ ] copy_at #
	[ ] copy_height_at at #
	
	[ ] toggle placed_at_bottom for everything in hand
	[ ] revert placed_at_bottom for everything in hand
	
	[ ] factor_b
	[ ] multiplier_b
	[ ] shifter
'''

func _enter_tree() -> void:
	add_brick(BrickStat.init({"name": "n_brick", "on_broken":["add_money 1"], "rarity":"common", "max_height":4}))
	add_brick(BrickStat.init({"name": "loop_brick", "on_place":["copy top"]}))
	add_brick(BrickStat.init({"name": "accumulator_brick", "on_hand_phase":["add_height 1", ""]}))
	add_brick(BrickStat.init({"name": "tree_brick", "on_stack_phase":["add_height 1"]}))
	add_brick(BrickStat.init({"name": "compression_brick", "on_place":["mul_height 2"], "on_brick_placed_above":[",height,,mul_height 0.5"], "max_height":3}))
	add_brick(BrickStat.init({"name": "brick_breaker", "on_place":["break_below 999"], "height":4}))
	add_brick(BrickStat.init({"name": "hammer", "on_place":["break_below 1"], "is_metal":true}))
	add_brick(BrickStat.init({"name": "sledgehammer", "on_place":["break_below 3"], "height":3}))
	add_brick(BrickStat.init({"name": "gold_brick", "on_broken":["add_money 1"], "height":1}))
	add_brick(BrickStat.init({"name": "greedy_brick", "on_place":["break_random_hand 1", "add_to_hand greedy_brick"], "height":2}))
	add_brick(BrickStat.init({"name": "handy_brick", "on_place":["draw 1"]}))
	add_brick(BrickStat.init({"name": "cardboard_brick", "on_broken":["draw 1"], "height":2}))
	add_brick(BrickStat.init({"name": "seeker_brick", "on_place":["seek 1"]}))
	
	
