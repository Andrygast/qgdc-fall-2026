extends Control
class_name EndScreen

@export var winlabel : RichTextLabel
@export var loselabel : RichTextLabel

var wintext : String = "You've won! You've built %s"
var winendings : Array[String] = [
	"a tower to rival the gods!",
	"your ivory tower to watch the world from.",
	"a mighty tower! \nWe should name it. Maybe Babel.",
	"a tower of bone to rule from.",
	"a spindle that scrapes the stars!"
]

var losetext : String = "You've lost! You survived %s rounds. \n%s"
var loseendings : Array[String] = [
	"Maybe you should have picked that other brick in the shop instead",
	"A little more than a leaning tower eh?",
	"This game is so rigged!",
	"Next run is it though.",
	"Still impressive, couldn't do much better as I am a line of text."
]

func _enter_tree() -> void:
	Game.endscreen = self
	modulate.a = 0.0

func win():
	reveal()
	winlabel.text = wintext % winendings[randi_range(0, len(winendings) - 1)]
	winlabel.visible = true
	

func lose():
	reveal()
	loselabel.text = losetext % [Game.round_number, loseendings[randi_range(0, len(loseendings) - 1)]]
	loselabel.visible = true

func reveal():
	z_index	= 1
	visible = true
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(modulate.r, modulate.g, modulate.b, 255.0), 100.0)
		
	await tween.finished
	


func _on_restart_button_pressed() -> void:
	get_tree().reload_current_scene()
