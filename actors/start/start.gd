extends Area2D
signal died

@onready var hit_timer := $HitTimer
@onready var sprite := $Sprite2D
@onready var collision := $CollisionShape2D

@export var health := 6

var is_dying := false

func _ready() -> void:
	sprite.material.set_shader_parameter("flash_modifier", 0.0)

func on_laser_hit(delta: float) -> void:
	if is_dying:
		return
		
	if hit_timer.is_stopped():
		health -= 1
		if health <= 0:
			die()
		else:
			hit_timer.start()
			trigger_flash()

func die() -> void:
	is_dying = true
	Global.is_player_controllable = false
	died.emit()
	
	# Disable collision so the laser stops hitting it during the animation
	collision.set_deferred("disabled", true)
	
	# Flash white on the final hit
	sprite.material.set_shader_parameter("flash_modifier", 1.0)
	
	# Pop outward slightly, then shrink and fade out
	var death_tween = create_tween().set_parallel(true)
	death_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	death_tween.tween_property(sprite, "scale", Vector2.ZERO, 0.25)
	death_tween.tween_property(sprite, "modulate:a", 0.0, 0.25)
	
	# Wait for the pop/shrink animation to complete before changing scenes
	await death_tween.finished
	SceneTransition.change_scene("res://levels/world/world.tscn")

func trigger_flash() -> void:
	sprite.material.set_shader_parameter("flash_modifier", 1.0)
	var tween = create_tween()
	tween.tween_property(sprite.material, "shader_parameter/flash_modifier", 0.0, 0.15)
