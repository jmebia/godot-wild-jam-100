extends CanvasLayer

@onready var fade: ColorRect = $Fade
@onready var thruster_sfx: AudioStreamPlayer2D = $ThrusterSFX

var _is_transitioning := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	fade.modulate.a = 0.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE

func change_scene(path: String, duration: float = 0.3, play_thrusters: bool = true, black_screen_duration: float = 2.0) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	fade.mouse_filter = Control.MOUSE_FILTER_STOP

	# 1. Fade to black first
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(fade, "modulate:a", 1.0, duration)
	await tween.finished

	# 2. Load the new scene while hidden behind the black screen
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_is_transitioning = false
		return

	# 3. Play thruster SFX while staying on the black screen
	if play_thrusters and thruster_sfx.stream:
		thruster_sfx.volume_db = 1.0
		thruster_sfx.play()
		await get_tree().create_timer(black_screen_duration).timeout

	# 4. Fade back in and smoothly fade out the thruster audio
	tween = create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(fade, "modulate:a", 0.0, duration)
	if thruster_sfx.playing:
		tween.tween_property(thruster_sfx, "volume_db", -40.0, duration)
	await tween.finished

	thruster_sfx.stop()
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false
