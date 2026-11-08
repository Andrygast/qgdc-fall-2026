class_name GoalLine
extends Control

var goaltexttemplate = "GOAL: %s"

func _enter_tree() -> void:
	Game.round_start.connect(set_goal)

func _process(delta: float) -> void:
	$Stacknumber.text = str(Game.stack.height())

func set_goal():
	$GoalText.text = goaltexttemplate % Game.goal
