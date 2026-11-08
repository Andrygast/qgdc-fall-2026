extends Node

const BRICK = preload("uid://cf50851oyxqs3")

var library: Dictionary[String, BrickStat] = {}

func add_brick(b_stat: BrickStat):
	library[b_stat.name] = b_stat

func get_random_brick() -> String:
	return library.keys().pick_random()

func generate_brick_from_stat(stat : BrickStat) -> Brick:
	var newbrick : Brick = BRICK.instantiate()
	var newstat: BrickStat = stat.duplicate()
	if newstat.height == 0: newstat.height = randi_range(newstat.min_height, newstat.max_height)
	newbrick.set_base_stat(newstat)
	return newbrick
	

func generate_brick_from_name(name : String) -> Brick:
	return generate_brick_from_stat(library[name])
	

func generate_random_brick() -> Brick:
	return generate_brick_from_name(get_random_brick())

func get_stat(name: String) -> BrickStat:
	return library[name]

'''# PARAMETERS
[X] "name"
[X] "description"
[X] "height"
[X] "rarity"
[X] "min_height"
[X] "max_height"
[X] "cost"
[X] "color"
[X] "tcolor"

# FLAGS
[X] "is_charged"
[X] "is_charge_source"
[X] "is_unbreakable"
[X] "is_metal"
[-] "is_natural"
[X] "innate"
[X] "plays_auto"
[X] "placed_at_bottom"
[X] "no_draw"
[X] "unplayable"
[-] "is_immovable"

# TRIGGERS
[-] "on_round_start"
[X] "on_place"
[X] "on_stack_phase"
[X] "on_hand_phase"
# #-brick-name, #relative position, #total_height_above, #-effect, #brick-effect
[ ] "on_brick_placed_above"
# #turns, #effect
[ ] "on_turn_wait"
[X] "on_round_end"
[X] "on_break"
[X] "on_charge"
[X] "on_draw"
'''

# EFFECTS
'''
NUMERICAL REFERENCES, +-#:
[X] height
[X] stack_height
[X] stack_count

[X] draw_height
[X] draw_count

[X] money

[X] curr
[X] top
[X] bottom

[X] bricks_placed
'''

'''
BRICK REFERENCES
[X] random
[X] copy
[X] mode
'''

'''
EFFECTS:
[X] set_height #
[X] add_height #
[X] mul_height #

[X] add_money #

[X] break
[X] break_above #
[X] break_below #
[X] break_random_hand #cards
[X] break_random_draw #cards
[X] del_random_draw #cards

[X] charge # (radius)

[X] jump #

[X] draw #
[X] select #
[X] add_to_hand "id"
[X] add_to_draw "id"

[X] play top of deck

[X] copy "id"
[X] copy_at #
[X] copy_height_at at #

[ ] toggle placed_at_bottom for everything in hand
[ ] revert placed_at_bottom for everything in hand

[ ] factor_b
[ ] multiplier_b
[ ] shifter
[ ] dirt
[ ] builder
[ ] iterator
'''

func _enter_tree() -> void:
	add_brick(BrickStat.init({"name": "n_brick", "on_break":["add_money 1"], "rarity":"common", "max_height":4, "description":"When broken, gain 1 credit", "color":Color(0.445, 0.457, 0.457, 1.0), "tcolor":Color(1.0, 1.0, 1.0, 1.0)}))
	add_brick(BrickStat.init({"name": "loop_brick", "on_place":["copy_at undertop"], "rarity":"legendary", "description":"When placed: copy the brick below this", "color":Color(0.373, 0.886, 0.161, 1.0), "tcolor":Color(0.886, 0.208, 0.216, 1.0)}))
	add_brick(BrickStat.init({"name": "accumulator_brick", "on_hand_phase":["add_height 1"], "rarity":"uncommon", "description":"When held in hand: increase the height of this brick by 1", "color":Color(0.161, 0.184, 0.804, 1.0), "tcolor":Color(0.881, 0.881, 0.881, 1.0)}))
	add_brick(BrickStat.init({"name": "tree_brick", "on_stack_phase":["add_height 1"], "rarity":"uncommon", "description":"Grows by 1 every turn", "color":Color(0.0, 0.408, 0.0, 1.0), "tcolor":Color(0.114, 0.718, 0.137, 1.0)}))
	add_brick(BrickStat.init({"name": "balloon_brick", "on_place":["mul_height 2.0"], "on_brick_placed_above":[",height,,mul_height 0.5,"], "max_height":3, "description":"Floats to double its height until more bricks are above it than its height", "color":Color(0.933, 0.933, 0.933, 1.0), "tcolor":Color(0.259, 0.69, 0.886, 1.0)}))
	add_brick(BrickStat.init({"name": "brick_breaker", "on_place":["break_below 999"], "height":4, "rarity":"rare", "description":"Breaks all bricks below it", "color":Color(11.905, 0.002, 0.0, 1.0), "tcolor":Color(1.0, 1.0, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "hammer", "is_metal":true, "on_place":["break_below 1"], "rarity":"uncommon", "description":"When placed: breaks the brick below it", "color":Color(0.401, 0.401, 0.401, 1.0), "tcolor":Color(0.553, 0.28, 0.1, 1.0)}))
	add_brick(BrickStat.init({"name": "sledgehammer", "on_place":["break_below 3"], "height":3, "rarity":"uncommon", "description":"When placed: breaks 3 bricks below it", "color":Color(0.553, 0.278, 0.098, 1.0), "tcolor":Color(0.4, 0.4, 0.4, 1.0)}))
	add_brick(BrickStat.init({"name": "gold_brick", "is_metal":true, "on_break":["add_money 3"], "height":1, "description":"When broken: gain 3 credits", "color":Color(1.0, 0.643, 0.0, 1.0), "tcolor":Color(0.775, 0.775, 0.775, 1.0)}))
	add_brick(BrickStat.init({"name": "greedy_brick", "on_place":["break_random_hand 1", "add_to_hand greedy_brick"], "height":2, "rarity":"uncommon", "description":"When placed: break a brick in hand and replace it with a copy of itself", "color":Color(0.38, 0.584, 0.227, 1.0), "tcolor":Color(0.745, 0.188, 0.298, 1.0)}))
	add_brick(BrickStat.init({"name": "handy_brick", "on_place":["draw 1"], "rarity":"uncommon", "description":"When placed: draw an additional card", "color":Color(0.314, 0.584, 0.824, 1.0), "tcolor":Color(0.949, 1.0, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "cardboard_brick", "on_break":["draw 1"], "height":2, "rarity":"uncommon", "description":"When broken: gives a random brick", "color":Color(0.739, 0.452, 0.257, 1.0), "tcolor":Color(0.169, 0.408, 0.827, 1.0)}))
	add_brick(BrickStat.init({"name": "seeker_brick", "on_place":["seek 1"], "no_draw":true, "rarity":"rare", "description":"When placed: select a brick from the draw pile to add to your hand", "color":Color(0.875, 0.353, 0.0, 1.0), "tcolor":Color(0.0, 0.0, 0.863, 1.0)}))
	add_brick(BrickStat.init({"name": "jumper_brick", "placed_at_bottom":true, "on_place":["toggle_placed_at_bottom"], "rarity":"uncommon", "description":"When placed: jump to the bottom of the stack, the next brick will also jump to the bottom of the stack", "color":Color(0.553, 0.0, 0.659, 1.0), "tcolor":Color(0.396, 0.843, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "silver_brick", "is_metal":true,"on_round_end":["add_money 4-(top-curr)"], "rarity":"uncommon", "height":2, "description":"At end of round: gain 5 credits minus the number of bricks above it", "color":Color(0.829, 0.829, 0.829, 1.0), "tcolor":Color(0.305, 0.305, 0.305, 1.0)})) 
	add_brick(BrickStat.init({"name": "reference_brick", "on_place":["copy_at bottom"], "rarity":"rare", "description":"When placed: copy the brick at the bottom of the stack", "color":Color(1.0, 1.0, 1.0, 1.0), "tcolor":Color(0.843, 0.294, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "shrub", "on_round_end":["add_money height"], "rarity":"uncommon", "description":"At end of round: gain credits equal to its height", "color":Color(0.149, 0.953, 0.0, 1.0), "tcolor":Color(0.0, 0.341, 0.0, 1.0)}))
	#add_brick(BrickStat.init({"name": "dirt_brick", "on_brick_placed_above":["add_money height"], "rarity":"uncommon", "description":"Double the effect of the brick above it", "color":Color(0.238, 0.093, 0.0, 1.0), "tcolor":Color(0.991, 0.612, 0.261, 1.0)})) #incomplete hc
	add_brick(BrickStat.init({"name": "battery_brick","is_metal":true, "is_charge_source":true, "rarity":"uncommon", "height":3, "description":"Big ahh charger", "color":Color(), "tcolor":Color(1.0, 0.867, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "arc_reactor_brick","is_metal":true, "is_charge_source":true, "rarity":"rare", "on_stack_phase":["charge 2"], "height":1, "description":"charge range of two", "color":Color(0.297, 0.458, 0.0, 1.0), "tcolor":Color(1.0, 0.867, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "copper_brick", "is_metal":true, "rarity":"common", "max_height":3, "description":"its in the walls", "color":Color(0.37, 0.227, 0.093, 1.0), "tcolor":Color(0.72, 0.588, 0.374, 1.0)}))
	add_brick(BrickStat.init({"name": "brick_phone", "on_charge":["draw 2"], "is_metal":true, "rarity":"rare", "height":1, "description":"When charged: draw 2 cards", "color":Color(), "tcolor":Color(0.311, 0.311, 0.311, 1.0)}))
	add_brick(BrickStat.init({"name": "builder_brick", "on_place":["height_buff 5"],  "rarity":"legendary", "height":1, "description":"Add its height to the next 5 bricks played above it", "color":Color(0.953, 0.29, 0.059, 1.0), "tcolor":Color(1.201, 1.233, 0.39, 1.0)}))
	add_brick(BrickStat.init({"name": "charity_brick", "on_brick_placed_above":["n_brick,,,add_money 1,"],  "rarity":"legendary", "height":1, "description":"Gain 1 credit when an n-brick is played above it", "color":Color(1.0, 0.78, 0.0, 1.0), "tcolor":Color(0.086, 0.8, 0.933, 1.0)}))
	add_brick(BrickStat.init({"name": "factor_brick", "on_place":["factor_b"],  "rarity":"uncommon", "height":1, "description":"When placed: set its height to the height of the brick below it multiplied by the height of the bottom brick", "color":Color(1.0, 1.0, 1.0, 1.0), "tcolor":Color(0.808, 0.0, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "multiplier_brick", "on_place":["multiplier_b"],  "rarity":"common", "height":2, "description":"When placed: set its height to its height multiplied by the first n-brick below it", "color":Color(1.0, 1.0, 1.0, 1.0), "tcolor":Color(0.0, 0.0, 0.867, 1.0)}))
	add_brick(BrickStat.init({"name": "shifter_brick", "on_stack_phase":["shifter_b"],  "rarity":"common", "height":3, "description":"Moves up or down randomly", "color":Color(0.329, 0.404, 0.29, 1.0), "tcolor":Color(0.706, 0.502, 0.424, 1.0)}))
	add_brick(BrickStat.init({"name": "portal_brick", "on_stack_phase":["portal_b"],  "rarity":"common", "min_height":1, "max_height":3, "description":"If there is another portal brick in the stack, when a brick equal or smaller than its height is played above it, it will move to be above the other portal", "color":Color(0.016, 0.0, 0.047, 1.0), "tcolor":Color(0.553, 0.263, 0.906, 1.0)}))
	add_brick(BrickStat.init({"name": "foundation_brick", "innate":true, "plays_auto":true, "is_unbreakable":true, "rarity":"uncommon", "height":3, "description":"They call it a strong start", "color":Color(0.576, 0.541, 0.475, 1.0), "tcolor":Color(0.209, 0.209, 0.209, 1.0)}))
	add_brick(BrickStat.init({"name": "claw_brick", "on_place":["claw_b height"], "rarity":"common", "height":1, "description":"Increases the height of the next claw brick by its height", "color":Color(0.2, 0.294, 0.471, 1.0), "tcolor":Color(0.686, 0.153, 0.149, 1.0)}))
	#add_brick(BrickStat.init({"name": "factory_brick", "rarity":"uncommon", "height":1, "description":"creates an n-brick when it charges another brick", "color":Color(), "tcolor":Color(1.0, 0.357, 0.196, 1.0)})) #not implememted
	add_brick(BrickStat.init({"name": "bomb_brick", "on_turn_wait":["2, break_above 2", "2, break_below 2", "2, break"], "on_break":["break_above 2", "break_below 2"], "rarity":"uncommon", "height":1, "description":"After 2 turns or if broken: breaks EVERYTHING within 2 bricks of it", "color":Color(), "tcolor":Color(1.0, 0.533, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "c4_brick", "is_metal":true, "on_turn_wait":["5, break_above 3", "5, break_below 3", "5, break"], "on_break":["break_above 3", "break_below 3"], "on_charge":["break_above 3", "break_below 3", "break"], "rarity":"uncommon", "height":2, "description":"After 5 turns or if broken or charged: breaks EVERYTHING within 3 bricks of it", "color":Color(0.314, 0.314, 0.314, 1.0), "tcolor":Color(0.737, 0.718, 0.02, 1.0)}))
	add_brick(BrickStat.init({"name": "tungsten_brick", "is_metal":true, "is_unbreakable":true, "is_immovable":true, "rarity":"common", "height":3, "description":"Tungy brick!!", "color":Color(0.0, 0.18, 0.341, 1.0), "tcolor":Color(0.247, 0.494, 0.553, 1.0)}))
	add_brick(BrickStat.init({"name": "printer_brick", "is_metal":true, "on_charge":["add_money 5"], "rarity":"uncommon", "height":1, "description":"When charged: gives 2 dollars ", "color":Color(), "tcolor":Color(1.0, 1.0, 1.0, 1.0)}))
	add_brick(BrickStat.init({"name": "arc_brick", "is_metal":true, "on_stack_phase":["charge height"], "rarity":"rare", "min_height":2, "max_height":3, "description":"Can be charged and charge from its height bricks away", "color":Color(0.332, 0.332, 0.332, 1.0), "tcolor":Color(0.996, 0.91, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "black_brick", "on_break":["add_to_hand copy"], "rarity":"uncommon", "height":1, "description":"When broken: goes back to hand", "color":Color(), "tcolor":Color(0.949, 0.38, 0.161, 1.0)}))
	#add_brick(BrickStat.init({"name": "protobrick", "on_brick_placed_above":["n_brick,,,, copy copy"], "rarity":"uncommon", "height":1, "description":"N-bricks placed above copy this brick", "color":Color(0.639, 0.675, 0.22, 1.0), "tcolor":Color(0.233, 0.247, 0.056, 1.0)})) #incomplete?
	add_brick(BrickStat.init({"name": "proxybrick", "on_place":["copy mode"], "rarity":"rare", "height":1, "description":"When placed: copies the most commonly occuring brick below it", "color":Color(0.523, 0.523, 0.523, 1.0), "tcolor":Color(0.0, 0.396, 0.565, 1.0)}))
	add_brick(BrickStat.init({"name": "iterator_brick", "on_place":["mode_add 1"], "rarity":"rare", "height":1, "description":"When placed: add 1 to the height of the most common brick in the stack", "color":Color(0.953, 0.698, 0.78, 1.0), "tcolor":Color(0.196, 0.439, 0.267, 1.0)}))
	add_brick(BrickStat.init({"name": "diamond_brick", "is_unbreakable":true, "on_place":["add_height 3*money", "add_money -money"], "rarity":"common", "height":1, "description":"When placed: increase its height by 3 multiplied by your credits, lose all your credits", "color":Color(0.553, 0.929, 1.0, 1.0), "tcolor":Color(1.0, 0.561, 0.749, 1.0)}))
	add_brick(BrickStat.init({"name": "shipment_brick", "on_stack_phase":["add_to_hand import_brick"], "rarity":"uncommon", "height":2, "description":"Add an import brick(height 3, costs 1 credit to play) to your hand", "color":Color(1.0, 0.29, 0.129, 1.0), "tcolor":Color(1.0, 1.0, 1.0, 1.0)}))
	add_brick(BrickStat.init({"name": "import_brick", "cost":1, "rarity":"evil", "height":3, "description":"When placed: lose 1 credit", "color":Color(0.737, 0.451, 0.259, 1.0), "tcolor":Color(0.773, 0.149, 0.137, 1.0)}))
	add_brick(BrickStat.init({"name": "log_brick", "is_natural":true, "on_break":["add_to_hand plank_brick", "add_to_hand plank_brick"], "rarity":"common", "height":3, "description":"When broken: add 2 plank bricks(height 1-3) to your hand", "color":Color(0.388, 0.217, 0.043, 1.0), "tcolor":Color(0.988, 0.714, 0.537, 1.0)}))
	add_brick(BrickStat.init({"name": "nokia_brick", "is_charge_source":true, "is_metal":true, "is_unbreakable":true, "on_stack_phase":["charge 2"], "rarity":"legendary", "height":4, "description":"Charges up to 2 bricks away", "color":Color(0.345, 0.373, 0.404, 1.0), "tcolor":Color(0.706, 0.694, 0.6, 1.0)}))
	#add_brick(BrickStat.init({"name": "recycler_brick", "rarity":"rare", "height":1, "description":"When 3 bricks are broken: add an n-brick to your hand", "color":Color(0.106, 0.098, 0.784, 1.0), "tcolor":Color(0.176, 0.784, 0.376, 1.0)})) #incomplete hc
	add_brick(BrickStat.init({"name": "heavy_brick", "no_draw":true, "rarity":"common", "height":5, "description":"Big fella coming through", "color":Color(0.574, 0.0, 0.0, 1.0), "tcolor":Color(1.0, 1.0, 1.0, 1.0)}))
	add_brick(BrickStat.init({"name": "adder_brick", "rarity":"common", "max_height":2, "on_place":["height_buff 1"], "description":"Add its own height to the next brick played", "color":Color(0.894, 0.0, 0.208, 1.0), "tcolor":Color(0.224, 0.224, 0.224, 1.0)}))
	add_brick(BrickStat.init({"name": "flywheel_brick", "is_metal":true, "on_place":["play_top_of_deck height"], "rarity":"common", "min_height":1, "max_height":2, "description":"When placed: play cards from the top of your deck equal to its height", "color":Color(0.235, 0.235, 0.235, 1.0), "tcolor":Color(0.714, 0.647, 0.357, 1.0)}))
	#add_brick(BrickStat.init({"name": "creator_brick", "on_brick_placed_above":["<<generate card of rarity of top + bottom>>"], "rarity":"rare", "height":2, "description":"When a brick is played above it: if the brick above and below are the same rarity, give a random brick of that rarity", "color":Color(1.0, 0.678, 0.0, 1.0), "tcolor":Color(0.0, 0.757, 0.0, 1.0)})) #incomplete hc
	add_brick(BrickStat.init({"name": "evil_brick", "on_stack_phase":["add_to_draw bricker_brick"], "on_break":["add_to_draw bricker_brick"], "rarity":"evil", "height":4, "description":"Add a bricker brick(unplayable) to your draw pile \nWhen broken: add a bricker brick to your draw pile", "color":Color(0.259, 0.0, 0.471, 1.0), "tcolor":Color(0.678, 0.0, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "bricker_brick", "unplayable":true, "rarity":"evil", "height":1, "description":"Bricked", "color":Color(), "tcolor":Color(0.808, 0.0, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "excited_brick", "plays_auto":true, "rarity":"common", "height":3, "description":"Whimsical and joyous", "color":Color(0.941, 0.267, 0.0, 1.0), "tcolor":Color(0.914, 0.973, 0.004, 1.0)})) 
	add_brick(BrickStat.init({"name": "deck_brick", "on_place":["mul_height draw_height/10.0"], "rarity":"common", "height":1, "description":"When placed: increase its height by the height of all the bricks in your draw pile divided by 10 (rounded down)", "color":Color(0.0, 0.467, 1.0, 1.0), "tcolor":Color()})) 
	add_brick(BrickStat.init({"name": "pandemic_brick", "on_stack_phase":["del_random_draw 1", "add_to_draw copy"], "rarity":"evil", "height":1, "description":"Transform a random brick in your draw pile into a copy of this brick", "color":Color(0.137, 0.824, 0.0, 1.0), "tcolor":Color(0.769, 0.0, 0.094, 1.0)})) 
	add_brick(BrickStat.init({"name": "mastermind_brick", "on_place":["add_height (evil_stack_count-1)*2"], "rarity":"evil", "height":1, "description":"Increases its height by 2 per evil brick in the stack", "color":Color(), "tcolor":Color(0.435, 0.0, 0.827, 1.0)}))
	#add_brick(BrickStat.init({"name": "henchmen_brick", "on_brick_placed_above":["nonevil,,,,add_height -1"], "rarity":"evil", "height":1, "description":"Decrease the height of the next non-evil brick by 1", "color":Color(), "tcolor":Color(0.526, 0.526, 0.526, 1.0)})) #incomplete hc
	add_brick(BrickStat.init({"name": "godot_brick", "on_place":["godot_b 1"], "rarity":"legendary", "height":2, "description":"When played: has a 50% chance of permanently increasing its height by 1", "color":Color(0.278, 0.549, 0.749, 1.0), "tcolor":Color(0.102, 0.102, 0.102, 1.0)}))
	add_brick(BrickStat.init({"name": "unity_brick", "on_stack_phase":["add_to_draw compiletime_brick"], "rarity":"evil", "height":5, "description":"Adds a compiletime brick(unplayable, destroys itself and draws one when held) to your draw pile \nWhen a compiletime brick is drawn, decrease the height of this brick by 1", "color":Color(0.345, 0.388, 0.424, 1.0), "tcolor":Color(0.773, 0.8, 0.82, 1.0)}))
	add_brick(BrickStat.init({"name": "compiletime_brick", "unplayable":true, "on_hand_phase":["break"], "on_break":["draw 1"], "on_draw":["unity_mod -1"], "rarity":"evil", "height":1, "description":"When held in hand: break \nWhen broken, draw a card", "color":Color(1.0, 1.0, 1.0, 1.0), "tcolor":Color(0.118, 0.867, 0.157, 1.0)}))
	add_brick(BrickStat.init({"name": "shredder_brick", "on_brick_placed_above":[",1,,,break"], "rarity":"rare", "height":1, "description":"Breaks bricks played above it", "color":Color(0.608, 0.631, 0.765, 1.0), "tcolor":Color(0.4, 0.275, 0.498, 1.0)}))
	#add_brick(BrickStat.init({"name": "rarity_brick", "<<on_brick_made_in_shop>>":["add_height raritycount"], "rarity":"uncommon", "height":1, "description":"When played: increases its height by the number of bricks of the chosen rarity in the stack", "color":Color(0.0, 0.0, 0.769, 1.0), "tcolor":Color(0.851, 0.535, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "investment_brick", "on_break":["add_money height"], "rarity":"uncommon", "max_height":3, "description":"When broken: gives money equal to its height", "color":Color(), "tcolor":Color(0.0, 0.729, 0.0, 1.0)}))
	add_brick(BrickStat.init({"name": "plank_brick", "is_natural":true, "rarity":"common", "min_height":1, "max_height":3, "description":"A durable support for your tower", "color":Color(0.565, 0.314, 0.145, 1.0), "tcolor":Color(1.0, 0.711, 0.475, 1.0)}))
	
	
