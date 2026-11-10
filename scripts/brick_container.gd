extends Container
class_name BrickContainer

@export var area : Control

@export var can_output: bool = false
@export var can_input: bool = false

func set_io(can_in:bool, can_out:bool):
	can_input = can_in
	can_output = can_out

var bricklist : Array[Brick] = []

var is_hovered: bool = false

signal brick_added(brick: Brick)
signal brick_removed(brick: Brick)

func add(brick: Brick):
	bricklist.append(brick)
	
	if brick.stored_container and brick.stored_container != self:
		brick.stored_container.remove(brick)
	
	if brick.get_parent() != null: brick.reparent(self)
	else: add_child(brick)
	
	brick.stored_container = self
	
	brick_added.emit(brick)

func create(brick_arg) -> Brick:
	var new_brick = BrickLibrary.generate_brick_from_name(brick_arg) if brick_arg is String else \
							BrickLibrary.generate_brick_from_stat(brick_arg)
	add(new_brick)
	Game.play_sound("create")
	return new_brick

func remove(brick: Brick):
	if bricklist.has(brick):
		bricklist.erase(brick)
	
	brick_removed.emit(brick)

func length() -> int:
	return len(bricklist)

func height() -> int:
	var total_height: int = 0
	for b: Brick in bricklist: total_height += b.curr_stat.height
	return total_height

func height_above(index: int) -> int:
	var total_height: int = 0
	for i in range(index+1, len(bricklist)):
		total_height += bricklist[i].curr_stat.height
	return total_height

func get_rarity_height(rarity: BrickStat.Rarity) -> int:
	var total_height: int = 0
	for b: Brick in bricklist:
		if b.curr_stat.rarity == rarity:
			total_height += b.curr_stat.height
	return total_height

func bot() -> Brick:
	return bricklist[0]

func top() -> Brick:
	return bricklist[-1]

func undertop() -> Brick:
	return bricklist[-2]

func set_index(brick: Brick, index: int):
	index = clampi(index, 0, len(bricklist)-1)
	move_child(brick, len(bricklist)-1-index)
	bricklist.pop_at(bricklist.find(brick))
	bricklist.insert(index, brick)

# UI STUFF

func _process(delta: float) -> void:
	if area: am_hovered(area.get_rect().has_point(get_global_mouse_position()))

func am_hovered(new_hovered : bool):
	if (not is_hovered and new_hovered) and Game.hovered_brick_container != self:
		Game.hovered_brick_container = self
		#print(name)
	if (is_hovered and not new_hovered) and Game.hovered_brick_container == self:
		Game.hovered_brick_container = null
		#print("null")
	
	is_hovered = new_hovered
