extends Node
class_name AudioManager

@export var breakaudio: AudioStreamPlayer
@export var placeaudio: AudioStreamPlayer
@export var drawaudio: AudioStreamPlayer
@export var chargeaudio: AudioStreamPlayer
@export var explodeaudio: AudioStreamPlayer
@export var createaudio: AudioStreamPlayer
@export var buyaudio: AudioStreamPlayer
@onready var music_player: AudioStreamPlayer = $MusicPlayer

# Called when the node enters the scene tree for the first time.
func _enter_tree() -> void:
	Game.audiomanager = self


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_music_player_finished() -> void:
	music_player.play()
