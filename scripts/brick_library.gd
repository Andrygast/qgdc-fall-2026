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
[ ] "name"
[ ] "description"
[ ] "height"
[ ] "rarity"
[ ] "min_height"
[ ] "max_height"

# FLAGS
[ ] "is_charged"
[ ] "is_charge_source"
[ ] "is_unbreakable"
[ ] "is_metal"
[ ] "is_natural"
[ ] "innate"
[ ] "plays_auto"
[ ] "placed_at_bottom"
[ ] "no_draw"
[ ] "unplayable"
[ ] "is_immovable"

# TRIGGERS
[ ] "on_round_start"
[X] "on_place"
[X] "on_stack_phase"
[X] "on_hand_phase"
# #-brick-name, #relative position, #total_height_above, #-effect, #brick-effect
[ ] "on_brick_placed_above"
# #turns, #effect
[ ] "on_turn_wait"
[ ] "on_round_end"
[X] "on_break"
[ ] "on_charge"'''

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

[ ] random_portal (excluding current position)

[ ] evil_stack_count # for mastermind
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
	add_brick(BrickStat.init({"name": "n_brick", "on_break":["add_money 1"], "rarity":"common", "max_height":4, "description":"When broken, gain 1 credit"}))
	add_brick(BrickStat.init({"name": "loop_brick", "on_place":["copy top"], "rarity":"legendary", "description":"When placed: copy the brick below this"}))
	add_brick(BrickStat.init({"name": "accumulator_brick", "on_hand_phase":["add_height 1"], "description":"When held in hand: increase the height of this brick by 1"}))
	add_brick(BrickStat.init({"name": "tree_brick", "on_stack_phase":["add_height 1"], "rarity":"uncommon", "description":"Grows by 1 every turn"}))
	add_brick(BrickStat.init({"name": "balloon_brick", "on_place":["mul_height 2"], "on_brick_placed_above":[",height,,mul_height 0.5"], "max_height":3, "description":"Floats to double its height until more bricks are above it than its height"}))
	add_brick(BrickStat.init({"name": "brick_breaker", "on_place":["break_below 999"], "height":4, "rarity":"rare", "description":"Breaks all bricks below it"}))
	add_brick(BrickStat.init({"name": "hammer", "on_place":["break_below 1"], "is_metal":true, "rarity":"uncommon", "description":"When placed: breaks the brick below it"}))
	add_brick(BrickStat.init({"name": "sledgehammer", "on_place":["break_below 3"], "height":3, "rarity":"uncommon", "description":"When placed: breaks 3 bricks below it"}))
	add_brick(BrickStat.init({"name": "gold_brick", "on_break":["add_money 1"], "height":1, "description":"When broken: gain 3 credits"}))
	add_brick(BrickStat.init({"name": "greedy_brick", "on_place":["break_random_hand 1", "add_to_hand greedy_brick"], "height":2, "rarity":"uncommon", "description":"When placed: break a brick in hand and replace it with a copy of itself"}))
	add_brick(BrickStat.init({"name": "handy_brick", "on_place":["draw 1"], "rarity":"uncommon", "description":"When placed: draw an additional card"}))
	add_brick(BrickStat.init({"name": "cardboard_brick", "on_break":["draw 1"], "height":2, "rarity":"uncommon", "description":"When broken: gives a random brick"}))
	add_brick(BrickStat.init({"name": "seeker_brick", "on_place":["seek 1"], "rarity":"rare", "description":"When placed: select a brick from the draw pile to add to your hand"}))
	add_brick(BrickStat.init({"name": "jumper_brick", "placed_at_bottom":true, "on_place":["toggle placed_at_bottom"], "rarity":"uncommon", "description":"When placed: jump to the bottom of the stack, the next brick will also jump to the bottom of the stack"})) #incomplete
	add_brick(BrickStat.init({"name": "silver_brick", "on_round_end":["add_money 5-(top-curr)"], "rarity":"uncommon", "height":2, "description":"At end of round: gain 5 credits minus the number of bricks above it"})) 
	add_brick(BrickStat.init({"name": "reference_brick", "on_place":["copy_at bottom"], "rarity":"rare", "description":"When placed: copy the brick at the bottom of the stack"}))
	add_brick(BrickStat.init({"name": "shrub", "on_round_end":["add_money height"], "rarity":"uncommon", "description":"At end of round: gain credits equal to its height"}))
	add_brick(BrickStat.init({"name": "dirt_brick", "on_brick_placed_above":["add_money height"], "rarity":"uncommon", "description":"Double the effect of the brick above it"})) #incomplete hc
	add_brick(BrickStat.init({"name": "battery_brick", "is_charge_source":true, "charge":1, "rarity":"uncommon", "height":3, "description":"Big ahh charger"}))
	add_brick(BrickStat.init({"name": "brick_phone", "on_charge":["draw 2"], "is_metal":true, "rarity":"rare", "height":1, "description":"When charged: draw 2 cards"}))
	add_brick(BrickStat.init({"name": "builder_brick", "on_brick_placed_above":[",,,"],  "rarity":"legendary", "height":1, "description":"Add its height to the next 5 bricks played above it"})) #incomplete hc
	add_brick(BrickStat.init({"name": "charity_brick", "on_brick_placed_above":["n_brick,,, add_money 1,"],  "rarity":"legendary", "height":1, "description":"Gain 1 credit when an n-brick is played above it"}))
	add_brick(BrickStat.init({"name": "factor_brick", "on_place":["factor_b"],  "rarity":"uncommon", "height":1, "description":"When placed: set its height to the height of the brick below it multiplied by the height of the bottom brick"})) #incomplete hc
	add_brick(BrickStat.init({"name": "multiplier_brick", "on_place":["multiplier_b"],  "rarity":"common", "height":2, "description":"When placed: set its height to its height multiplied by the first n-brick below it"})) #incomplete hc
	add_brick(BrickStat.init({"name": "shifter_brick", "on_place":["shifter_b"],  "rarity":"common", "height":3, "description":"Moves up or down randomly"})) #incomplete hc
	add_brick(BrickStat.init({"name": "portal_brick", "on_stack_phase":["portal_brick"],  "rarity":"common", "min_height":1, "max_height":3, "description":"If there is another portal brick in the stack, when a brick equal or smaller than its height is played above it, it will move to be above the other portal"})) #incomplete hc
	add_brick(BrickStat.init({"name": "foundation_brick", "innate":true, "plays_auto":true, "is_unbreakable":true, "rarity":"uncommon", "height":3, "description":"They call it a strong start"})) #incomplete
	add_brick(BrickStat.init({"name": "claw_brick", "on_brick_placed_above":["claw_brick,,,add_height height"], "rarity":"common", "height":1, "description":"Increases the height of the next claw brick by its height"})) #incomplete
	#add_brick(BrickStat.init({"name": "factory_brick", "rarity":"uncommon", "height":1, "description":"creates an n-brick when it charges another brick"})) #not implememted
	add_brick(BrickStat.init({"name": "bomb_brick", "on_turn_wait":["2, break_above 2", "2, break_below 2", "2, break"], "on_break":["break_above 2", "break_below 2"], "rarity":"uncommon", "height":1, "description":"After 2 turns or if broken: breaks EVERYTHING within 2 bricks of it"}))
	add_brick(BrickStat.init({"name": "c4_brick", "on_turn_wait":["5, break_above 3", "5, break_below 3", "5, break"], "on_break":["break_above 3", "break_below 3"], "on_charge":["break_above 3", "break_below 3", "break"], "rarity":"uncommon", "height":2, "description":"After 5 turns or if broken or charged: breaks EVERYTHING within 3 bricks of it"}))
	add_brick(BrickStat.init({"name": "tungsten_brick", "is_metal":true, "is_unbreakable":true, "is_immovable":true, "rarity":"common", "height":3, "description":"Tungy brick!!"}))
	add_brick(BrickStat.init({"name": "printer_brick", "on_charge":["add_money 3"], "rarity":"uncommon", "height":1, "description":"When charged: gives 2 dollars "}))
	add_brick(BrickStat.init({"name": "arc_brick", "on_stack_phase":["charge height"], "rarity":"rare", "min_height":2, "max_height":3, "description":"Can be charged and charge from its height bricks away"}))
	add_brick(BrickStat.init({"name": "black_brick", "on_break":["add_to_hand copy"], "rarity":"uncommon", "height":1, "description":"When broken: goes back to hand"}))
	add_brick(BrickStat.init({"name": "protobrick", "on_brick_placed_above":["n_brick,,,, copy copy"], "rarity":"uncommon", "height":1, "description":"N-bricks placed above copy this brick"})) #incomplete?
	add_brick(BrickStat.init({"name": "proxybrick", "on_place":["copy mode"], "rarity":"rare", "height":1, "description":"When placed: copies the most commonly occuring brick below it"})) #incomplete?
	add_brick(BrickStat.init({"name": "iterator_brick", "on_stack_phase":["copy mode"], "rarity":"rare", "height":1, "description":"When placed: add 1 to the height of the most common brick in the stack"})) #incomplete hc
	add_brick(BrickStat.init({"name": "diamond_brick", "on_place":["add_height 3*money", "add_money -money"], "rarity":"common", "height":1, "description":"When placed: increase its height by 3 multiplied by your credits, lose all your credits"}))
	add_brick(BrickStat.init({"name": "shipment_brick", "on_stack_phase":["add_to_hand import_brick"], "rarity":"uncommon", "height":2, "description":"Add an import brick to your hand"}))
	add_brick(BrickStat.init({"name": "import_brick", "on_place":["add_money -1"], "rarity":"evil", "height":3, "description":"When placed: lose 1 credit"}))
	add_brick(BrickStat.init({"name": "log_brick", "is_natural":true, "on_break":["add_to_hand plank_brick"], "rarity":"common", "height":3, "description":"When broken: add 2 plank bricks to your hand"}))
	add_brick(BrickStat.init({"name": "nokia_brick", "is_charge_source":true, "is_unbreakable":true, "on_stack_phase":["charge 2"], "rarity":"legendary", "height":4, "description":"Charges up to 2 bricks away"}))
	add_brick(BrickStat.init({"name": "recycler_brick", "rarity":"rare", "height":1, "description":"When 3 bricks are broken: add an n-brick to your hand"})) #incomplete hc
	add_brick(BrickStat.init({"name": "heavy_brick", "no_draw":true, "rarity":"common", "height":5, "description":"Big fella coming through"}))
	add_brick(BrickStat.init({"name": "adder_brick", "no_draw":true, "rarity":"common", "height":5, "description":"Add one height to the next brick played"})) #incomplete 
	add_brick(BrickStat.init({"name": "flywheel_brick", "on_place":["play_top_of_deck height"], "rarity":"common", "min_height":1, "max_height":2, "description":"When placed: play cards from the top of your deck equal to its height"}))
	add_brick(BrickStat.init({"name": "creator_brick", "on_brick_placed_above":["<<generate card of rarity of top + bottom>>"], "rarity":"rare", "height":2, "description":"When a brick is played above it: if the brick above and below are the same rarity, give a random brick of that rarity"})) #incomplete hc
	add_brick(BrickStat.init({"name": "evil_brick", "on_stack_phase":["add_to_draw bricker_brick"], "on_break":["add_to_draw bricker_brick"], "rarity":"evil", "height":6, "description":"Add a bricker brick to your draw pile \nWhen broken: add a bricker brick to your draw pile"}))
	add_brick(BrickStat.init({"name": "bricker_brick", "is_unbreakable":true, "on_hand_phase":["break"], "rarity":"evil", "height":6, "description":"Bricked"}))
	add_brick(BrickStat.init({"name": "excited_brick", "plays_auto":true, "rarity":"common", "height":3, "description":"Whimsical and joyous"})) 
	add_brick(BrickStat.init({"name": "deck_brick", "on_place":["mul_height draw_height/10"], "rarity":"common", "height":1, "description":"When placed: increase its height by the height of all the bricks in your draw pile divided by 10 (rounded down)"})) 
	add_brick(BrickStat.init({"name": "pandemic_brick", "on_stack_phase":["del_random_draw 1", "add_to_draw copy"], "rarity":"evil", "height":1, "description":"Transform a random brick in your draw pile into a copy of this brick"})) 
	add_brick(BrickStat.init({"name": "mastermind_brick", "on_stack_phase":["add_height evil_stack_count * 2"], "rarity":"evil", "height":1, "description":"Increases its height by 2 per evil brick in the stack"})) #incomplete hc
	add_brick(BrickStat.init({"name": "henchmen_brick", "on_brick_placed_above":["nonevil,,,,add_height -1"], "rarity":"evil", "height":1, "description":"Decrease the height of the next non-evil brick by 1"})) #incomplete hc
	add_brick(BrickStat.init({"name": "godot_brick", "on_place":["50% chance to perm increase height when played"], "rarity":"legendary", "height":2, "description":"When played: has a 50% chance of permanently increasing its height by 1"})) #incomplete hc
	add_brick(BrickStat.init({"name": "unity_brick", "on_stack_phase":["add_to_draw compiletime_brick"], "rarity":"evil", "height":5, "description":"Adds a compiletime brick to your draw pile \nWhen a compiletime brick is drawn, decrease the height of this brick by 1"}))
	add_brick(BrickStat.init({"name": "compiletime_brick", "unplayable":true, "on_hand_phase":["break"], "<<on_draw>>":["<<make_unity_smaller 1>>"], "rarity":"evil", "height":1, "description":"When held in hand: break \nWhen broken, draw a card"})) #incomplete hc
	add_brick(BrickStat.init({"name": "shredder_brick", "on_brick_placed_above":[",1,,,break"], "rarity":"rare", "height":1, "description":"Breaks bricks played above it"}))
	add_brick(BrickStat.init({"name": "rarity_brick", "<<on_brick_made_in_shop>>":["add_height raritycount"], "rarity":"uncommon", "height":1, "description":"When played: increases its height by the number of bricks of the chosen rarity in the stack"}))
	add_brick(BrickStat.init({"name": "investment_brick", "on_break":["add_money height"], "rarity":"uncommon", "height":1, "description":"When broken: gives money equal to its height"}))
	add_brick(BrickStat.init({"name": "plank_brick", "is_natural":true, "rarity":"common", "min_height":1, "max_height":3, "description":"A durable support for your tower"}))
	
	
