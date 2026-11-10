class_name HUD
extends Control

@export_category("SCREENSHAKE")
@export_range(0, 1) var trauma: float = 0
@export var power: float = 2
@export var max_time: float = 1
@export var max_shake: float = 10
@export var max_rotation: float = 2
@onready var trauma_falloff: float = 1./max_time

@export var displacement = Vector2.ZERO

func _ready() -> void:
	Game.hud = self
	pivot_offset = size / 2.0

func _process(delta: float) -> void:
	shake_screen()
	trauma -= trauma_falloff * delta
	trauma = clampf(trauma, 0., 1.)

func screenshake_floor(strength: float):
	trauma = clampf(trauma, strength, 1.)

func screenshake(strength: float):
	trauma += strength
	trauma = clampf(trauma, 0., 1.)

func shake_screen():
	var magnitude: float = max_shake * pow(trauma, power)
	var x: float = randf_range(-magnitude, magnitude)
	var y: float = randf_range(-magnitude, magnitude)
	
	var rotation_magnitude: float = max_rotation * pow(trauma, power)
	var r: float = randf_range(-rotation_magnitude, rotation_magnitude)
	
	rotation_degrees = r
	
	position = displacement + Vector2(x, y)


func _on_restart_button_pressed() -> void:
	print("restart")
	Game.restart_game()


func _on_res_pressed() -> void:
	print("restart")
	Game.restart_game()
