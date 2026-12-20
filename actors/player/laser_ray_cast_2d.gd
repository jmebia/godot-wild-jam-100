extends RayCast2D

@export var cast_speed := 7000.0
@export var max_length := 1400.0
@export var start_distance := 40.0
@export var growth_time := 0.1
@export var color := Color.WHITE: set = set_color
@export var is_casting := false: set = set_is_casting

@onready var laser_start : AudioStreamPlayer2D = $LaserStartSFX
@onready var laser_end : AudioStreamPlayer2D = $LaserEndSFX
@onready var laser_hitting_sfx : AudioStreamPlayer2D = $LaserHittingSFX


var tween: Tween = null

@onready var line_2d: Line2D = $Line2D
@onready var collision_particles: GPUParticles2D = $CollisionParticles2D

@onready var line_width := line_2d.width


func _ready() -> void:
	set_color(color)
	line_2d.points[0] = Vector2.DOWN * start_distance
	line_2d.points[1] = Vector2.DOWN * start_distance
	line_2d.visible = false

	collision_particles.emitting = false
	set_physics_process(is_casting)


func _physics_process(delta: float) -> void:
	target_position.y = move_toward(
		target_position.y,
		max_length,
		cast_speed * delta
	)

	var laser_end_position := target_position
	force_raycast_update()

	if is_colliding():
		laser_end_position = to_local(get_collision_point())
		collision_particles.position = laser_end_position

		var collider = get_collider()
		if collider != null and collider.has_method("on_laser_hit"):
			collider.on_laser_hit(delta)
		
		if !laser_hitting_sfx.playing:
			laser_hitting_sfx.play()
	
	line_2d.points[1] = laser_end_position
	collision_particles.emitting = is_colliding()


func set_is_casting(new_value: bool) -> void:
	if is_casting == new_value:
		return
	is_casting = new_value
	set_physics_process(is_casting)

	if line_2d == null:
		return

	if is_casting:
		var laser_start := Vector2.DOWN * start_distance
		line_2d.points[0] = laser_start
		line_2d.points[1] = laser_start
		appear()
	else:
		target_position = Vector2.ZERO
		collision_particles.emitting = false
		if laser_hitting_sfx.playing:
			laser_end.play(0.1)
			laser_hitting_sfx.stop()
		disappear()


func appear() -> void:
	laser_start.play()
	line_2d.visible = true
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.tween_property(line_2d, "width", line_width, growth_time * 2.0).from(0.0)


func disappear() -> void:
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.tween_property(line_2d, "width", 0.0, growth_time).from_current()
	tween.tween_callback(line_2d.hide)


func set_color(new_color: Color) -> void:
	color = new_color
	if line_2d == null:
		return
	line_2d.modulate = new_color
	collision_particles.modulate = new_color
