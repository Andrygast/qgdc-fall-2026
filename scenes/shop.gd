extends Control
class_name Shop

@export var MainCont : BrickContainer
@export var NCont : BrickContainer
@export var ConCont : HBoxContainer
@export var MainSize : int = 5
@export var NSize : int = 1
@export var ConSize : int = 3

func _ready() -> void:
	Game.shop = self

func open():
	visible = true
	refresh()
	# get 5 bricks in the shop
	
	# generate item tags with 
	
	pass

func refresh():
	for brick : Brick in MainCont.bricklist:
		brick.queue_free()
	MainCont.bricklist.clear()
	
	for brick in NCont.bricklist:
		brick.queue_free()
	NCont.bricklist.clear()
	
	
	for i in MainSize:
		print("made brick")
		MainCont.add(generate())
	
	for i in NSize:
		NCont.add(gen_n())
	

func generate() -> Brick:
	return BrickLibrary.generate_random_brick()

func gen_n():
	return BrickLibrary.generate_brick_from_name("n_brick")

	
func close():
	visible = false
	Game.new_round()

func _on_button_button_down() -> void:
	close()
