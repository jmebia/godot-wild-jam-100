extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	$AudioStreamPlayer.play()
	$LiberatedPlanetsCount.text = str(Global.worlds_saved)
	
	$AnimationPlayer.play("show")

func color_red(duration: float = 1.5) -> void:
	if !Global.saved_world_1:
		_tween_to_red($Blueplanet, duration)
	
	if !Global.saved_world_2:
		_tween_to_red($RedPlanet, duration)
	
	if !Global.saved_world_3:
		_tween_to_red($BlackPlanet, duration)


func _tween_to_red(planet: CanvasItem, duration: float) -> void:
	var target := Color.INDIAN_RED
	var tween := create_tween().set_parallel(true)
	tween.tween_property(planet, "modulate:r", target.r, duration)
	tween.tween_property(planet, "modulate:g", target.g, duration)
	tween.tween_property(planet, "modulate:b", target.b, duration)

func play_show2() -> void:
	$AnimationPlayer.play("show2")
