extends RichTextLabel

@onready var deck: Draw = $"../../PanelContainer/Deck"

var decksize
var decktext = "DECK: %s"

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	decksize = len(deck.bricklist)
	text = decktext % decksize
