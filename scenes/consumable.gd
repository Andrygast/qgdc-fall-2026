class_name Consumable
extends Control

const USE_TRAUMA: float = 0.4

@export var c_name: String = "consumable"
@export var description: String = "blibber blabber"

@export var effect: String = ""
@export var cost: int = 10

@onready var consumable_label: RichTextLabel = %ConsumableLabel

var dragged : bool = false
var dragged_start_pos := Vector2()
var mouse_offset := Vector2()

@export var stored_container : BrickContainer = null


func _process(delta: float) -> void:
	if dragged:
		global_position = get_global_mouse_position() - mouse_offset


func use(brick : Brick):
	Game.money -= cost
	await EffectParser.parse_effect(brick, effect)
	queue_free()
	

func _on_texture_button_button_down() -> void:
	if Game.selected_consumable == self:
		Game.selected_consumable = null
		$SelectedContainer.hide()
	elif Game.money < cost:
		spawn_particle("money", "no money!")
	else:
		Game.selected_consumable = self
		$SelectedContainer.show()
		
	
	#mouse_offset = get_local_mouse_position()
	#dragged = true
	#dragged_start_pos = position
	#z_index = 1

func spawn_particle(type:String, text:String):
	await Game.spawn_particle(type, text, global_position + Vector2(size.x / 2 - 40, -24))

#func _on_texture_button_button_up() -> void:
	#if dragged:
		#dragged = false
		#z_index = 0
		#
		#if Game.hovered_brick:
			#
			#if Game.money < cost:
				#position = dragged_start_pos
				#spawn_particle("money", "no money!")
			#else:
				#Game.money -= cost
				#use(Game.hovered_brick)
				#queue_free()
			#
		#else:
			#position = dragged_start_pos


func _on_texture_button_mouse_entered() -> void:
	Game.hovered_consumable = self


func _on_texture_button_mouse_exited() -> void:
	if Game.hovered_consumable == self:
		Game.hovered_consumable = null
