@tool
@icon("res://assets/sprites/icon.svg")
extends Resource
class_name BrickStat

@export var name: String = "brick"
@export var description: String = ""

@export_category("Game Stats")
@export var height: int = 1

@export var is_charged: bool = false

@export var is_charge_source: bool = false
@export var is_unbreakable: bool = false
@export var is_metal: bool = false
@export var is_natural: bool = false

@export var innate: bool = false
@export var plays_automatically: bool = false
@export var placed_at_bottom: bool = false

@export var no_draw: bool = false
@export var unplayable: bool = false

@export var is_immovable: bool = false

enum Rarity {
	Evil,
	Common,
	Uncommon,
	Rare,
	Legendary,
}
	
@export var rarity: Rarity = Rarity.Common 

# GAME
	# ROUND
		# TURN
			# PLACE
			# STACK PHASE (TOP TO BOTTOM)
			# HAND PHASE (TOP TO BOTTOM)
			# BRICK PLACED ABOVE (BOTTOM TO TOP)

@export_category("Triggers")
@export var round_start = [""]

@export var place = [""]
@export var stack_phase = [""]
@export var hand_phase = [""]
# #-brick-name, #relative position, #total_height_above, #-effect #brick-effect

# balloon
# ", height, , mul_height 0.5"
@export var brick_placed_above = [""]

# #turns, #effect
@export var turn_wait = []

@export var round_end = [""]

@export var broken = [""]
@export var charged = [""]


'''
NUMERICAL REFERENCES, +-#:
	[ ] height
	[ ] stack_height
	[ ] stack_count
	
	[ ] evil_stack_count # for mastermind
	
	[ ] draw_height
	[ ] draw_count
	
	[ ] money
	
	[ ] curr
	[ ] top
	[ ] bottom
	
	[ ] bricks_placed
	
	[ ] random_portal (excluding current position)
'''

'''
STRING REFERENCES
	[ ] random_brick
	[ ] copy
	[ ] mode_brick
'''

'''
EFFECTS:
	[ ] set height by #
	[ ] mod money by #
	[ ] mod height by #
	[ ] mul height by #
	[ ] break
	[ ] break above by #
	[ ] break below by #
	[ ] charge by radius #
	
	[ ] jump to position #
	
	[ ] select # bricks from deck
	[ ] break random brick in hand
	[ ] break random brick in deck
	[ ] remove random brick in deck
	
	[ ] +draw #
	[ ] add to hand "id"
	[ ] add to deck "id"
	
	[ ] play top of deck
	
	[ ] transform to "id"
	
	[ ] copy_all at #
	[ ] copy_height at #
	[ ] copy_ability at #
	
	[ ] toggle placed_at_bottom for everything in hand
	[ ] revert placed_at_bottom for everything in hand
	
	[ ] factor_b
	[ ] multiplier_b
	[ ] shifter
'''

@export_category("Spawn Stats")
@export var min_height: int = 1
@export var max_height: int = 1
