class_name Particle
extends Control

@export var lifetime: float = 1.0

@onready var label: RichTextLabel = $Label
@onready var texture: TextureRect = $Texture

func _ready() -> void:
	var tween = create_tween()
	tween.tween_property(texture, "scale", Vector2.ZERO, lifetime)
	tween.parallel().tween_property(texture, "rotation", PI, lifetime)
	tween.parallel().tween_property(texture, "modulate:a", 0.0, lifetime)
	
	tween.parallel().tween_property(label, "theme_override_font_sizes/normal_font_size", 1, lifetime).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	
	await tween.finished
	print(global_position)
	queue_free()

func set_text(text: String):
	$Label.text = text

func set_color(color: Color):
	$Texture.self_modulate = color
