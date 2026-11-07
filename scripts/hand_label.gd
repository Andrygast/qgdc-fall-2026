extends RichTextLabel

@onready var hand: Hand = $"../../PanelContainer/Hand"

var handsize
var handtext = "HAND: %s"

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	handsize = len(hand.bricklist)
	text = handtext % handsize
