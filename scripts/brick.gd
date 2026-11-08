class_name Brick
extends Control

const BREAK_TRAUMA: float = 0.4

@export var base_stat: BrickStat
@export var round_stat: BrickStat

@onready var brick_label: RichTextLabel = %BrickLabel

var turn_number_placed: int = 0

var height: int:
	set(val):
		base_stat.height = val
		if base_stat.height <= 0: break_brick()
	get:
		return base_stat.height

var dragged : bool = false
var dragged_start_pos := Vector2()
var mouse_offset := Vector2()
@export var stored_container : BrickContainer = null

func _ready() -> void:
	set_base_stat(base_stat)
	#modulate = Color(randf_range(0, 1.0), randf_range(0, 1.0), randf_range(0, 1.0))

func spawn_particle(type:String, text:String):
	if stored_container == Game.stack or stored_container == Game.draw:
		await Game.spawn_particle(type, text, global_position + Vector2(size.x + 20, -24))
	elif stored_container == Game.hand:
		await Game.spawn_particle(type, text, global_position + Vector2(-50, -24))
	else: # centered
		await Game.spawn_particle(type, text, global_position + Vector2(size.x / 2, -24))

func hide_tags():
	$CostContainer.hide()
	$RarityContainer.hide()

func show_tags():
	$CostContainer.show()
	$RarityContainer.show()

func set_base_stat(new_base: BrickStat):
	base_stat = new_base
	
	if %BrickLabel: %BrickLabel.text = base_stat.name
	if %HeightLabel: %HeightLabel.text = str(base_stat.height)
	if %CostLabel: %CostLabel.text = str(base_stat.get_cost())
	if %RarityLabel: %RarityLabel.text = BrickStat.Rarity.find_key(base_stat.rarity)
	custom_minimum_size.y = Game.UNIT_SIZE * max(1, base_stat.height)
	
	$TextureButton.modulate = base_stat.color
	$MarginContainer.modulate = base_stat.tcolor

func break_brick():
	await spawn_particle("break", "broke!")
	
	for break_effect in base_stat.on_break:
		await EffectParser.parse_effect(self, break_effect)
	
	discard()
	Game.hud.screenshake(BREAK_TRAUMA)
	await get_tree().create_timer(Delay.BREAK).timeout
	
	#print("awaiting")
	#await get_tree().create_timer(Delay.BREAK).timeout
	#print("finished awaiting")
	

func charge():
	if not base_stat.is_metal or base_stat.is_charged: return
	
	await spawn_particle("charge", "charged")
	
	for charge_effect in base_stat.on_charge:
		await EffectParser.parse_effect(self, charge_effect)
	

func discard():
	add_to(Game.discard)


func _process(delta: float) -> void:
	if dragged:
		global_position = get_global_mouse_position() - mouse_offset


func add_to(new_container : BrickContainer):
	new_container.add(self)
	

func _on_texture_button_button_down() -> void:
	if not stored_container.can_output: return
	
	mouse_offset = get_local_mouse_position()
	dragged = true
	dragged_start_pos = position
	z_index = 1

func _on_texture_button_button_up() -> void:
	if dragged:
		dragged = false
		z_index = 0
		
		if Game.hovered_brick_container and \
			Game.hovered_brick_container != stored_container and \
			Game.hovered_brick_container.can_input:
			
			if Game.money >= base_stat.cost:
				Game.money -= base_stat.cost
				if Game.hovered_brick_container == Game.draw:
					# this brick has been purchased
					hide_tags()
					base_stat.cost = 0
				
				if Game.hovered_brick_container == Game.hand:
					# this brick has been seeked
					Game.reduce_seek()
				
				add_to(Game.hovered_brick_container)
			else:
				position = dragged_start_pos
				spawn_particle("special", "no money!")
		else:
			position = dragged_start_pos
			#print(stored_container.bricklist.find(self))
			#stored_container.move_child(self, stored_container.bricklist.find(self))


func _on_texture_button_mouse_entered() -> void:
	Game.hovered_brick = self


func _on_texture_button_mouse_exited() -> void:
	if Game.hovered_brick == self:
		Game.hovered_brick = null
