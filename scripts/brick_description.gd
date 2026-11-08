class_name BrickDescription
extends VBoxContainer

@export var namebox : RichTextLabel
@export var descbox : RichTextLabel

var get_rand_desc : bool = true
var random_decs  : Array[String] = [
	"Hello there, I am a description",
	"Give this game full points in your jam review!",
	"Hit the like and subscribe button to never miss another upload",
	"Wishlist Superant on Steam!",
	"Consider joining Queen's Indie Development Studio!",
	"Wow, your hand looks bricked up!",
	"Wow, your deck looks bricked up!",
	"Wow, your tower looks bricked up!",
	"Hopefully nobody tries to slay your spire!",
	"Reach the goal exactly to get extra money!",
	"Play another brick already",
	"Surely the next brick will be good",
	"May a legendary bless you in the next shop",
	"Balalala",
	"Note to self: add more descriptions if there is time"
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Game.descriptor = self


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Game.hovered_brick != null:
		namebox.text = Game.hovered_brick.base_stat.name
		descbox.text = Game.hovered_brick.base_stat.description
		get_rand_desc = true
	else:
		if get_rand_desc == true:
			get_rand_desc = false
			namebox.text = ""
			descbox.text = random_decs[randi_range(0, len(random_decs) - 1)]
