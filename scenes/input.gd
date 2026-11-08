extends Node
@onready var your_subviewport: SubViewport = $CanvasLayer/SubViewportContainer/SubViewport

func _unhandled_input(event):
	your_subviewport.push_input(event)
