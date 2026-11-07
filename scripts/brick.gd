class_name Brick
extends Control

@export var base_stat: BrickStat

var height : int = 1
var pixel_height : int = height * 40

var dragged : bool = false
var dragged_start_pos := Vector2()
var mouse_offset := Vector2()
@export var stored_container : BrickContainer = null


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if get_parent() is BrickContainer:
		#print("my parent is a container")
		parent_new(get_parent() as BrickContainer)
	
	modulate = Color(randf_range(0, 1), randf_range(0, 1), randf_range(0, 1))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if dragged:
		global_position = get_global_mouse_position() - mouse_offset

func move_to(container : BrickContainer, index : int):
	if container.name == "Stack":
		global_position = Vector2(container.global_position.x, (container.global_position.y + container.size.y) - (pixel_height * index + pixel_height + 10 * index))
	else:
		global_position = Vector2(container.global_position.x, container.global_position.y * pixel_height * index + 10 * index)

func parent_new(container : BrickContainer):
	#print("new container: ", stored_container, container)
	if stored_container and stored_container.bricklist.has(self):
		stored_container.bricklist.erase(self)
	stored_container = container
	container.bricklist.append(self)
	reparent(container)

func _on_texture_button_button_down() -> void:
	mouse_offset = get_local_mouse_position()
	dragged = true
	dragged_start_pos = position
	


func _on_texture_button_button_up() -> void:
	dragged = false
	
	if Game.hovered_brick_container and Game.hovered_brick_container != stored_container:
		parent_new(Game.hovered_brick_container)
	
	
	move_to(stored_container, len(stored_container.bricklist) - 1)


func _on_mouse_entered() -> void:
	await get_tree().process_frame
	Game.hovered_brick_container = stored_container
