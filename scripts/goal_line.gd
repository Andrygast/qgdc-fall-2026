class_name GoalLine
extends Control

var goaltexttemplate = "GOAL: %s"

func _enter_tree() -> void:
	Game.goal_line = self
	Game.round_start.connect(set_goal)

func _process(delta: float) -> void:
	$Stacknumber.text = str(Game.stack.height())
	position.y = Game.stack.position.y + Game.stack.size.y - Game.UNIT_SIZE * Game.goal

func set_goal():
	$GoalText.text = goaltexttemplate % Game.goal
