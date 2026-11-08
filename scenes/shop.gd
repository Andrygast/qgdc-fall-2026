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
	Game.draw.set_io(true, false)
	Game.stack.set_io(false, false)
	Game.hand.set_io(false, false)
	
	visible = true
	refresh()

func refresh():
	for brick : Brick in MainCont.bricklist:
		brick.queue_free()
	MainCont.bricklist.clear()
	
	for brick in NCont.bricklist:
		brick.queue_free()
	NCont.bricklist.clear()
	
	
	for i in MainSize:
		MainCont.add(BrickLibrary.generate_random_brick())
	
	for i in NSize:
		NCont.add(BrickLibrary.generate_brick_from_name("n_brick"))

	
func close():
	visible = false
	Game.new_round()

func _on_button_button_down() -> void:
	close()
