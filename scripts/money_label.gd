extends RichTextLabel

@export var format_text: String = "MONEY: {money}"

func _ready() -> void:
	Game.money_changed.connect(update_label)
	update_label(Game.money)

func update_label(money: int) -> void:
	text = format_text.format({"money": money})
