extends Sprite2D

@export var max_tilt_degrees := 15.0
@export var tilt_speed := 10.0

@onready var laser := get_parent().get_node("LaserRayCast2D")
@onready var thrusters : AudioStreamPlayer2D = $ThrusterSFX
@onready var left_flame := $LeftFlame
@onready var right_flame := $RightFlame

func _ready() -> void:
	left_flame.stop()
	left_flame.hide()
	right_flame.stop()
	right_flame.hide()

func _process(delta: float) -> void:
	var direction := Input.get_axis("ui_left", "ui_right") # -1.0 (left), 0.0, or +1.0 (right)
	var target_rotation := deg_to_rad(direction * max_tilt_degrees)
	rotation = lerp(rotation, target_rotation, tilt_speed * delta)
	
	if Global.is_player_controllable:
		
		# SFX handlers
		if Input.is_action_pressed("ui_left") or Input.is_action_pressed("ui_right"):
			if !thrusters.playing:
				thrusters.play()
				if get_parent().game_hud != null:
					get_parent().game_hud.set_laser_indicator(false)
		elif thrusters.playing:
			thrusters.stop()
			
		
		if Input.is_action_pressed("move_left"):
			right_flame.play()
			right_flame.show()
		else:
			right_flame.stop()
			right_flame.hide()
		
		if Input.is_action_pressed("move_right"):
			left_flame.show()
			left_flame.play()
		else:
			left_flame.stop()
			left_flame.hide()


		
		if is_zero_approx(direction) and is_zero_approx(rotation):
			rotation = 0.0
			if get_parent().game_hud != null:
				get_parent().game_hud.set_laser_indicator(true)
		else:
			laser.is_casting = false
		
		if Input.is_action_pressed("ui_accept") and rotation == 0:
			laser.is_casting = true
		
		if Input.is_action_just_released("ui_accept"):
			laser.is_casting = false
	else:
		laser.is_casting = false
