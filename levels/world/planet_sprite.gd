extends Sprite2D
signal win_planet

@export var entity_scene: PackedScene
@export var earth_radius := 1027.0 # Match your Earth's unscaled CircleShape2D radius
@export var emerge_depth := 60.0 # How many pixels underground it starts
@export var emerge_duration := 1.0 # Seconds it takes to reach the surface
@export var entity_limit := 4 # How many entities can be spawned at the same time
@export var active_entities := 0
@export var entities_on_world := 8
@export var entities_spawned := 0
@export var entities_defeated := 0

@export var max_rotation_speed: float = 0.8
@export var idle_rotation_speed: float = 0.04
@export var acceleration: float = 0.8 # Increased from 0.1 so it reaches max speed in 1 second
@export var deceleration: float = 0.8

var current_speed: float = 0.0
var last_turn_direction: float = 1.0 # Default to 1.0 so it spins counter-clockwise on start

@onready var spawn_monster_sfx : AudioStreamPlayer2D = $SpawnMonsterSFX

func _physics_process(delta: float) -> void:
	var turn_direction := Input.get_axis("ui_left", "ui_right")
	var target_speed: float = 0.0
	var rate: float = deceleration
	
	if turn_direction != 0:
		last_turn_direction = turn_direction
		target_speed = turn_direction * max_rotation_speed
		rate = acceleration
	else:
		# Coast back down to the idle speed in the last turned direction
		target_speed = last_turn_direction * idle_rotation_speed
		rate = deceleration
	
	current_speed = move_toward(current_speed, target_speed, rate * delta)
	rotation -= current_speed * delta

func spawn_entity_on_surface() -> void:
	if entity_scene == null:
		return

	var new_entity = entity_scene.instantiate()

	# 1. Pick a random angle around the circle
	var random_angle := randf_range(0.0, TAU)
	var spawn_direction := Vector2.from_angle(random_angle)

	# 2. Calculate local positions (uses unscaled texture radius since Sprite2D is the parent)
	var underground_pos := spawn_direction * (earth_radius - emerge_depth)
	var surface_pos := spawn_direction * earth_radius

	# 3. Start underground, align upright, and draw behind the Earth sprite
	new_entity.position = underground_pos
	new_entity.rotation = spawn_direction.angle() + PI / 2.0
	new_entity.show_behind_parent = true
	if !spawn_monster_sfx.playing:
		spawn_monster_sfx.play()
	
	active_entities += 1
	entities_spawned += 1
	
	get_parent().gamehub.set_kaiju_count(entities_on_world-entities_defeated)
	get_parent().gamehub.set_active_kaiju_count(active_entities)


	new_entity.died.connect(_on_monster_died)

	# 4. Parent to Earth Sprite2D so it spins automatically
	add_child(new_entity)

	# 5. Tween smoothly from underground to the surface
	var tween := new_entity.create_tween()
	tween.tween_property(new_entity, "position", surface_pos, emerge_duration)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

func _on_timer_timeout() -> void:
	if entities_spawned < entities_on_world:
		if active_entities < entity_limit:
			spawn_entity_on_surface()

func _on_monster_died() -> void:
	active_entities -= 1
	entities_defeated += 1
	get_parent().gamehub.set_kaiju_count(entities_on_world-entities_defeated)
	get_parent().gamehub.set_active_kaiju_count(active_entities)	
	if entities_defeated >= entities_on_world:
		win_planet.emit()
