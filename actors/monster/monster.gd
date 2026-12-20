extends Area2D
signal died

@onready var hit_timer := $HitTimer
@onready var sprite := $Sprite2D
@onready var collision := $CollisionShape2D

@export var health := 6

var base_scale: Vector2
var bounce_tween: Tween
var is_dying := false

func _ready() -> void:
	sprite.material.set_shader_parameter("flash_modifier", 0.0)
	base_scale = sprite.scale
	start_bounce_animation()

func start_bounce_animation() -> void:
	bounce_tween = create_tween().set_loops()
	var duration = randf_range(0.3, 0.45)
	
	bounce_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bounce_tween.tween_property(sprite, "scale", Vector2(base_scale.x * 1.15, base_scale.y * 0.9), duration)
	bounce_tween.tween_property(sprite, "scale", Vector2(base_scale.x * 1.0, base_scale.y * 1.10), duration)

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
	died.emit()
	
	# Disable collision immediately so the laser stops interacting with it
	collision.set_deferred("disabled", true)
	
	# Stop the idle bounce so it doesn't fight the death tween
	if bounce_tween:
		bounce_tween.kill()
		
	# Flash white on the final blow
	sprite.material.set_shader_parameter("flash_modifier", 1.0)
	
	# Pop outward slightly, then shrink to zero and fade out
	var death_tween = create_tween().set_parallel(true)
	death_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	death_tween.tween_property(sprite, "scale", Vector2.ZERO, 0.25)
	death_tween.tween_property(sprite, "modulate:a", 0.0, 0.25)
	
	# Wait for the animation to finish, then delete the node
	death_tween.chain().tween_callback(queue_free)

func trigger_flash() -> void:
	sprite.material.set_shader_parameter("flash_modifier", 1.0)
	var tween = create_tween()
	tween.tween_property(sprite.material, "shader_parameter/flash_modifier", 0.0, 0.15)
