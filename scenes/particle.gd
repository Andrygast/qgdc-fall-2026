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
	
	tween.parallel().tween_property(label, "scale", Vector2.ZERO, lifetime).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	#tween.parallel().tween_property(label, "theme_override_font_sizes/normal_font_size", 1, lifetime).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	
	#set_font_scale(1.0)
	
	await tween.finished
	print(global_position)
	queue_free()

func set_text(text: String):
	$Label.text = text

func set_font_scale(font_scale: float):
	#$Label.remove_theme_font_size_override("normal_font_size")
	print("scale changed", +int(48.0*font_scale))
	$Label.add_theme_font_size_override("normal_font_size", int(48.0*font_scale))
	#$Label.add_theme_font_size_override("normal_font_size", 2)

func set_color(color: Color):
	$Texture.self_modulate = color
