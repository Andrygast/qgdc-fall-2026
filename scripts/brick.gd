class_name Brick
extends Control

const BREAK_TRAUMA: float = 0.4

@export var base_stat: BrickStat
var curr_stat: BrickStat:
	set(val):
		curr_stat = val
	get:
		if curr_stat == null: return base_stat
		return curr_stat

@onready var brick_label: RichTextLabel = %BrickLabel

var turn_number_placed: int = 0

var belongs_to_deck: bool = false

var height: int:
	set(val):
		curr_stat.height = val
		if %HeightLabel: %HeightLabel.text = str(curr_stat.height)
		custom_minimum_size.y = Game.UNIT_SIZE * max(1, curr_stat.height)
		
		if curr_stat.height <= 0: break_brick()
	get:
		return curr_stat.height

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
		await Game.spawn_particle(type, text, global_position + Vector2(size.x / 2 - 40, -24))

func hide_tags():
	$CostContainer.hide()
	$RarityContainer.hide()

func show_tags():
	$CostContainer.show()
	$RarityContainer.show()

func set_base_stat(new_base: BrickStat):
	base_stat = new_base
	
	if curr_stat == base_stat:
		# do not update if curr_stat is overriding
		
		if %BrickLabel: %BrickLabel.text = base_stat.name
		if %HeightLabel: %HeightLabel.text = str(base_stat.height)
		if %CostLabel: %CostLabel.text = str(base_stat.get_cost())
		if %RarityLabel: %RarityLabel.text = BrickStat.Rarity.find_key(base_stat.rarity)
		custom_minimum_size.y = Game.UNIT_SIZE * max(1, base_stat.height)
		
		$TextureButton.modulate = base_stat.color
		$MarginContainer.modulate = base_stat.tcolor

func set_curr_stat(new_stat: BrickStat):
	curr_stat = new_stat
	
	if new_stat == null:
		set_base_stat(base_stat)
		return
	
	if %BrickLabel: %BrickLabel.text = curr_stat.name
	if %HeightLabel: %HeightLabel.text = str(curr_stat.height)
	if %CostLabel: %CostLabel.text = str(curr_stat.get_cost())
	if %RarityLabel: %RarityLabel.text = BrickStat.Rarity.find_key(curr_stat.rarity)
	custom_minimum_size.y = Game.UNIT_SIZE * max(1, curr_stat.height)
	
	$TextureButton.modulate = curr_stat.color
	$MarginContainer.modulate = curr_stat.tcolor

func break_brick():
	if curr_stat.is_unbreakable:
		await spawn_particle("unbreakable", "unbreakable!")
		return
	
	await spawn_particle("break", "broke!")
	
	for break_effect in curr_stat.on_break:
		await EffectParser.parse_effect(self, break_effect)
	
	Game.play_sound("break")
	Game.hud.screenshake(BREAK_TRAUMA)
	await get_tree().create_timer(Delay.BREAK).timeout
	discard()
	
	#print("awaiting")
	#await get_tree().create_timer(Delay.BREAK).timeout
	#print("finished awaiting")

func delete():
	queue_free()
	stored_container.remove(self)

func charge():
	if curr_stat.is_charge_source:
		curr_stat.is_charged = true
		return
	if not curr_stat.is_metal or curr_stat.is_charged: return
	
	Game.play_sound("charge")
	curr_stat.is_charged = true
	await spawn_particle("charge", "charged")
	
	for charge_effect in curr_stat.on_charge:
		await EffectParser.parse_effect(self, charge_effect)
	

func discard():
	add_to(Game.discard)


func _process(delta: float) -> void:
	if dragged:
		global_position = get_global_mouse_position() - mouse_offset


func add_to(new_container : BrickContainer):
	new_container.add(self)
	

func _on_texture_button_button_down() -> void:
	if Game.selected_consumable != null:
		Game.selected_consumable.use(Game.hovered_brick)
	
	if not stored_container.can_output: return
	
	mouse_offset = get_local_mouse_position()
	dragged = true
	dragged_start_pos = position
	z_index = 1

func permanent() -> Brick:
	belongs_to_deck = true
	return self

func _on_texture_button_button_up() -> void:
	if dragged:
		dragged = false
		z_index = 0
		
		if Game.hovered_brick_container and \
			Game.hovered_brick_container != stored_container and \
			Game.hovered_brick_container.can_input:
			
			if Game.money < curr_stat.cost:
				position = dragged_start_pos
				spawn_particle("money", "no money!")
			elif curr_stat.unplayable and Game.hovered_brick_container == Game.stack:
				position = dragged_start_pos
				spawn_particle("special", "unplayable")
			else:
				Game.money -= curr_stat.cost
				if Game.hovered_brick_container == Game.draw:
					# this brick has been purchased
					belongs_to_deck = true
					hide_tags()
					curr_stat.cost = 0
				
				if Game.hovered_brick_container == Game.hand:
					# this brick has been seeked
					Game.reduce_seek()
				
				add_to(Game.hovered_brick_container)
		else:
			position = dragged_start_pos
			#print(stored_container.bricklist.find(self))
			#stored_container.move_child(self, stored_container.bricklist.find(self))


func _on_texture_button_mouse_entered() -> void:
	Game.hovered_brick = self


func _on_texture_button_mouse_exited() -> void:
	if Game.hovered_brick == self:
		Game.hovered_brick = null
