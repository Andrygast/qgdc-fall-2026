class_name GoalLine
extends Control

@onready var goaltext : RichTextLabel = $GoalText
@onready var stackcount : RichTextLabel = $Stacknumber

var goaltexttemplate = "GOAL: %s"

func _enter_tree() -> void:
	Game.round_start.connect(set_goal)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	stackcount.text = str(Game.stack_height)

func set_goal():
	$GoalText.text = goaltexttemplate % Game.current_goal
