extends CanvasLayer

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("shoot"):
		$SpaceIdle.hide()
	elif Input.is_action_just_released("shoot"):
		$SpaceIdle.show()
	
	if Input.is_action_just_pressed("move_left"):
		$ArrowLeftIdle.hide()
	elif Input.is_action_just_released("move_left"):
		$ArrowLeftIdle.show()
	
	if Input.is_action_just_pressed("move_right"):
		$ArrowRightIdle.hide()
	elif Input.is_action_just_released("move_right"):
		$ArrowRightIdle.show()
