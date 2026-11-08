extends RichTextLabel

@export var format_text = "CONTAINER: {length}"
@export var container: BrickContainer

func _process(delta: float) -> void:
	text = format_text.format({"length":container.length(), "height":container.height()})
