@tool
@icon("res://assets/sprites/brick-icon.svg")
extends Resource
class_name BrickStat

enum Rarity {
	Evil,
	Common,
	Uncommon,
	Rare,
	Legendary,
}

@export var name: String = "brick"
@export var description: String = ""

@export var color: Color = Color.RED
@export var tcolor: Color = Color.WHITE

@export_category("Game Stats")
@export var height: int = 0
@export var rarity: Rarity = Rarity.Common
@export var cost: int = 0

@export_category("Spawn Stats")
@export var min_height: int = 1
@export var max_height: int = 1

@export_category("Flags")
@export var is_charged: bool = false

@export var is_charge_source: bool = false
@export var is_unbreakable: bool = false
@export var is_metal: bool = false
@export var is_natural: bool = false

@export var innate: bool = false
@export var plays_auto: bool = false
@export var placed_at_bottom: bool = false

@export var no_draw: bool = false
@export var unplayable: bool = false

@export var is_immovable: bool = false
	

# GAME
	# ROUND
		# TURN
			# PLACE
			# STACK PHASE (TOP TO BOTTOM)
			# HAND PHASE (TOP TO BOTTOM)
			# BRICK PLACED ABOVE (BOTTOM TO TOP)

@export_category("Triggers")
@export var on_round_start: Array
@export var on_place: Array
@export var on_stack_phase: Array
@export var on_hand_phase: Array
# #-brick-name, #relative position, #total_height_above, #-effect #brick-effect
@export var on_brick_placed_above: Array
# #turns, #effect
@export var on_turn_wait: Array
@export var on_round_end: Array
@export var on_break: Array
@export var on_charge: Array
@export var on_draw: Array

func set_height(new_height: int) -> BrickStat:
	height = new_height
	return self

func get_cost() -> int:
	match rarity:
		Rarity.Evil: return 1
		Rarity.Common: return 3
		Rarity.Uncommon: return 5
		Rarity.Rare: return 7
		Rarity.Legendary: return 9
	return 0

static func parse_rarity(rarity_str: String):
	match rarity_str:
		"evil": return Rarity.Evil
		"common": return Rarity.Common
		"uncommon": return Rarity.Uncommon
		"rare": return Rarity.Rare
		"legendary": return Rarity.Legendary
		_:
			printerr("invalid rarity_str: ", rarity_str)
			return Rarity.Common

const ARGS = [
	"name",
	"description",
	"color",
	"tcolor",
	
	"height",
	"rarity",
	"cost",
	
	"min_height",
	"max_height",
	
	"is_charged",
	"is_charge_source",
	"is_unbreakable",
	"is_metal",
	"is_natural",
	"innate",
	"plays_auto",
	"placed_at_bottom",
	"no_draw",
	"unplayable",
	"is_immovable",
	
	"on_round_start",
	"on_place",
	"on_stack_phase",
	"on_hand_phase",
	
	"on_brick_placed_above",
	"on_turn_wait",
	"on_round_end",
	"on_break",
	"on_charge",
	"on_draw",
]

static func init(args: Dictionary) -> BrickStat:
	for arg in args:
		if arg not in ARGS:
			printerr("%s has invalid init property %s" % [args["name"], arg])
	
	var temp: Array[String] = []
	return BrickStat.new(
		args.get("name", "brick"),
		args.get("description", ""),
		args.get("color", Color.RED),
		args.get("tcolor", Color.WHITE),
		
		args.get("height", 0),
		parse_rarity(args.get("rarity", "common")),
		args.get("cost", 0),
		
		args.get("min_height", 1),
		args.get("max_height", 1),
		
		args.get("is_charged", false),
		args.get("is_charge_source", false),
		args.get("is_unbreakable", false),
		args.get("is_metal", false),
		args.get("is_natural", false),
		args.get("innate", false),
		args.get("plays_auto", false),
		args.get("placed_at_bottom", false),
		args.get("no_draw", false),
		args.get("unplayable", false),
		args.get("is_immovable", false),
		
		args.get("on_round_start", []),
		args.get("on_place", []),
		args.get("on_stack_phase", []),
		args.get("on_hand_phase", []),
		
		args.get("on_brick_placed_above", []),
		args.get("on_turn_wait", []),
		args.get("on_round_end", []),
		args.get("on_break", []),
		args.get("on_charge", []),
		args.get("on_draw", []),
	)

func _init(p_name="brick", p_description="", p_color=Color.RED, p_tcolor=Color.WHITE, 
		p_height=0, p_rarity=Rarity.Common, p_cost=0, p_min_height=1, p_max_height=1,

		p_is_charged = false, p_is_charge_source = false, p_is_unbreakable = false, p_is_metal = false, 
		p_is_natural = false, p_innate = false, p_plays_auto = false, p_placed_at_bottom = false, 
		p_no_draw = false, p_unplayable = false, p_is_immovable = false, 
		
		p_on_round_start:Array = [], p_on_place:Array = [], p_on_stack_phase:Array = [], 
		p_on_hand_phase:Array = [], p_on_brick_placed_above:Array = [], 
		p_on_turn_wait:Array = [], p_on_round_end:Array = [], p_on_break:Array = [], 
		p_on_charge:Array = [], p_on_draw:Array = []) -> void:
	
	name = p_name
	description = p_description

	rarity = p_rarity
	height = p_height

	min_height = p_min_height
	max_height = p_max_height
	
	color = p_color
	tcolor = p_tcolor
	cost = p_cost
	
	is_charged = p_is_charged
	is_charge_source = p_is_charge_source
	is_unbreakable = p_is_unbreakable
	is_metal = p_is_metal
	is_natural = p_is_natural
	innate = p_innate
	plays_auto = p_plays_auto
	placed_at_bottom = p_placed_at_bottom
	no_draw = p_no_draw
	unplayable = p_unplayable
	is_immovable = p_is_immovable
	
	on_round_start = p_on_round_start
	on_place = p_on_place
	on_stack_phase = p_on_stack_phase
	on_hand_phase = p_on_hand_phase
	on_brick_placed_above = p_on_brick_placed_above
	on_turn_wait = p_on_turn_wait
	on_round_end = p_on_round_end
	on_break = p_on_break
	on_charge = p_on_charge
	on_draw = p_on_draw
