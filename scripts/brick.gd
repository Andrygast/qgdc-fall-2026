class_name Brick
extends Control

const BREAK_TRAUMA: float = 0.4

@export var base_stat: BrickStat
@export var round_stat: BrickStat

@onready var brick_label: RichTextLabel = %BrickLabel

var height : int = 1
var pixel_height : int = height * 40

var dragged : bool = false
var dragged_start_pos := Vector2()
var mouse_offset := Vector2()
@export var stored_container : BrickContainer = null

func _ready() -> void:
	set_base_stat(base_stat)
	#modulate = Color(randf_range(0, 1.0), randf_range(0, 1.0), randf_range(0, 1.0))

const PARTICLE = preload("uid://c6g40ahjix7o1")

func spawn_particle(type:String, text:String):
	var particle: Particle = PARTICLE.instantiate()
	Game.hud.add_child(particle)
	particle.set_text(text)
	match type:
		"height": particle.set_color(Color.GREEN)
		"money": particle.set_color(Color.YELLOW)
		"break": particle.set_color(Color.RED)
		_: particle.set_color(Color.PURPLE)
	particle.global_position = global_position
	print("spawned particle", particle, particle.global_position)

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

func break_brick():
	for break_effect in base_stat.on_break:
		await EffectParser.parse_effect(self, break_effect)
	
	spawn_particle("money", "broke!")
	
	discard()
	Game.hud.screenshake(BREAK_TRAUMA)
	
	print("awaiting")
	await get_tree().create_timer(Delay.BREAK).timeout
	print("finished awaiting")
	

func charge():
	for charge_effect in base_stat.on_charge:
		EffectParser.parse_effect(self, charge_effect)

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
			add_to(Game.hovered_brick_container)
		else:
			position = dragged_start_pos
			#print(stored_container.bricklist.find(self))
			#stored_container.move_child(self, stored_container.bricklist.find(self))
