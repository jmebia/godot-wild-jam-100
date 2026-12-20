extends Node2D

@onready var monster_count_label := $MonsterCountLabel
@onready var planet_sprite := $PlanetSprite
@onready var player := $Player
@onready var gamehub := $GameHud

@export var planet_integrity := 100.0
@export var min_monster_damage_per_tick := .2
@export var max_monster_damage_per_tick := .4

const WIN_ALL_DIALOG = preload("res://dialog/win_level_3_all.dialogue")
const LOST_ALL_DIALOG = preload("res://dialog/lost_level_3_all.dialogue")
const WIN_DIALOG = preload("res://dialog/win_level_3_partial.dialogue")
const LOST_DIALOG = preload("res://dialog/lost_level_3_partial.dialogue")

func _ready() -> void:
	$Music.play()
	$IntegrityCheckTimer.start()
	gamehub.set_planet_integrity(planet_integrity)
	planet_sprite.win_planet.connect(on_win)
	Global.is_player_controllable = true


func on_win() -> void:
	Global.worlds_saved += 1
	Global.saved_world_3 = true
	$IntegrityCheckTimer.stop()
	Global.is_player_controllable = false
	
	if Global.worlds_saved >= Global.total_worlds:
		DialogueManager.show_dialogue_balloon(WIN_ALL_DIALOG, "start")
	elif Global.worlds_saved < Global.total_worlds:
		DialogueManager.show_dialogue_balloon(WIN_DIALOG, "start")

func _on_integrity_check_timer_timeout() -> void:
	var ents: int = planet_sprite.active_entities
	var total_damage := 0.0

	for i in ents:
		total_damage += randf_range(min_monster_damage_per_tick, max_monster_damage_per_tick)

	if total_damage > 0.0:
		planet_integrity -= total_damage 
		gamehub.set_planet_integrity(planet_integrity)
	
	if planet_integrity <= 0.0:
		$IntegrityCheckTimer.stop()
		Global.is_player_controllable = false
		if Global.worlds_saved != 0:
			DialogueManager.show_dialogue_balloon(LOST_DIALOG, "start")
		elif Global.worlds_saved <= 0:
			DialogueManager.show_dialogue_balloon(LOST_ALL_DIALOG, "start")
			
	
