extends RichTextLabel

@export var format_text: String = "ROUND: {round}/{winning_round}"

func _ready() -> void:
	Game.round_start.connect(update_label)
	update_label()

func update_label() -> void:
	text = format_text.format({"round": Game.round_number, "winning_round":Game.winning_round})
