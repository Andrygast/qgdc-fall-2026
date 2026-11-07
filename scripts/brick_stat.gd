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

@export var placed_at_bottom: bool = true

@export var no_draw: bool = false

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

@export_category("Triggers")
@export var round_start = [""]
@export var place = [""]
@export var stack_phase = [""]
@export var hand_phase = [""]
@export var round_end = [""]

@export var broken = [""]
@export var charged = [""]

# #-brick-name, #relative position, #total_height_above, #-effect #brick-effect

# balloon
# ", height, , mul_height 0.5"

@export var brick_placed_above = [""]
# #turns, #effect
@export var turn_wait = []

'''
NUMERICAL REFERENCES, +-#:
	[ ] height
	[ ] stack_height
	
	[ ] curr
	[ ] top
	[ ] bottom
	
	[ ] random_portal (excluding current position)
'''

'''
STRING REFERENCES
	[ ] random_brick
'''

'''
EFFECTS:
	[ ] mod money by #
	[ ] mod height by #
	[ ] mul height by #
	[ ] break
	[ ] break above by #
	[ ] break below by #
	[ ] charge by radius #
	
	[ ] jump to position #
	
	[ ] select # bricks from deck
	[ ] +draw #
	
	[ ] copy_all at #
	[ ] copy_height at #
	[ ] copy_ability at #
	
	[ ] break random brick in hand
	[ ] add brick in hand "id"
'''

@export_category("Spawn Stats")
@export var min_height: int = 1
@export var max_height: int = 1
