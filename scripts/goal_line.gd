class_name GoalLine
extends Control

var goaltexttemplate = "goal: [font_size=48]%s[/font_size]"

func _enter_tree() -> void:
	Game.goal_line = self
	Game.round_start.connect(set_goal)

func _process(delta: float) -> void:
	$Stacknumber.text = str(Game.stack.height())
	position.y = 1016 + Game.stack.position.y - (-Game.stack.size.y + 1080 - 64 ) \
				 - Game.UNIT_SIZE * Game.goal

func set_goal():
	$GoalText.text = goaltexttemplate % Game.goal
