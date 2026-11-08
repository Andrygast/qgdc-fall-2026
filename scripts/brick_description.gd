class_name BrickDescription
extends VBoxContainer

@export var namebox : RichTextLabel
@export var descbox : RichTextLabel

var old_brick : Brick
var desc_text : String

var get_rand_desc : bool = true
var checked_attributes = false
var random_decs  : Array[String] = [
	"Hello there, I am a description",
	"Give this game [wave]full points[/wave] in your jam review!",
	"Hit the [color=dodger_blue]like[/color] and [color=red]subscribe[/color] button to never miss another upload",
	"[rainbow freq=12.0, speed=0.02]Wishlist Superant on Steam![/rainbow]",
	"Consider joining Queen's Indie Development Studio!",
	"Wow, your hand looks bricked up!",
	"Wow, your deck looks bricked up!",
	"Wow, your tower looks bricked up!",
	"Hopefully nobody tries to slay your spire!",
	"Hit the goal exactly to get extra [wave amp = 30.0][color=dark_goldenrod]money[/color]!",
	"Play another brick already",
	"[tornado radius=8]Surely[/tornado] the next brick will be good",
	"May a legendary bless you in the next shop",
	"Balalala",
	"Note to self: add more descriptions if there is time",
	"Careful with that thing!"
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Game.descriptor = self


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Game.hovered_brick != null:
		if old_brick != Game.hovered_brick:
			desc_text = ""
			if Game.hovered_brick.curr_stat.is_charged:
				desc_text += "\n[color=gold]Charged![/color]"
			if Game.hovered_brick.curr_stat.is_charge_source:
				desc_text += "\n[color=yellow]Charger[/color]"
			if Game.hovered_brick.curr_stat.is_immovable:
				desc_text += "\n[color=indigo]Unmovable[/color]"
			if Game.hovered_brick.curr_stat.is_metal:
				desc_text += "\n[color=web_gray]Conductor[/color]"
			if Game.hovered_brick.curr_stat.is_unbreakable:
				desc_text += "\n[color=medium_blue]Unbreakable[/color]"
			if Game.hovered_brick.curr_stat.no_draw:
				desc_text += "\n[color=dark_red]No Draw[/color]"
			if Game.hovered_brick.curr_stat.plays_auto:
				desc_text += "\n[color=orange]Plays Automatically[/color]"
			if Game.hovered_brick.curr_stat.unplayable:
				desc_text += "\n[color=magenta]Unplayable[/color]"
			old_brick = Game.hovered_brick
		namebox.text = Game.hovered_brick.curr_stat.name
		descbox.text = Game.hovered_brick.curr_stat.description + desc_text
		get_rand_desc = true
	elif Game.hovered_consumable != null:
		namebox.text = Game.hovered_consumable.c_name
		descbox.text = Game.hovered_consumable.description
	else:
		checked_attributes = false
		if get_rand_desc == true:
			get_rand_desc = false
			namebox.text = "Description"
			descbox.text = random_decs[randi_range(0, len(random_decs) - 1)]
