extends ColorRect

@export var notifier : VisibleOnScreenNotifier2D

var movedirc : float = 1.0
var velocity : float

func _ready() -> void:
	generate_move()

func _process(delta: float) -> void:
	global_position.y = global_position.y + movedirc * delta
	print(global_position)

func generate_move():
	velocity = randf_range(150.0, 500.0)
	global_position.x = randi_range(0, 1920)
	movedirc = sign(randi_range(-1,0) + 0.5) * velocity
	if movedirc < 0:
		global_position.y = 1380
	else:
		global_position.y = -300
	
	size.x = randi_range(50,150)
	size.y = size.x + randi_range(25,100)
	notifier.rect.size = size
	
	color = Color(randf_range(0,1), randf_range(0,1), randf_range(0,1))

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	generate_move()
