extends Node2D

@onready var planet_sprite := $PlanetSprite
@onready var player := $Player

const WIN_DIALOG = preload("res://dialog/win_level.dialogue")

func _ready() -> void:
	$Music.play()
	planet_sprite.win_planet.connect(on_win)
	Global.is_player_controllable = true
	Global.saved_world_1 = false
	Global.saved_world_2 = false
	Global.saved_world_3 = false
	Global.worlds_saved = 0
	

func on_win() -> void:
	Global.is_player_controllable = false
	DialogueManager.show_dialogue_balloon(WIN_DIALOG, "start")
