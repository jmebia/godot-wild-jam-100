extends CanvasLayer

@export_file("*.tscn") var main_menu_scene: String = "res://levels/start/world.tscn"

@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SFXSlider
@onready var resume_button: Button = %ResumeButton
@onready var quit_button: Button = %QuitButton

var _music_bus: int
var _sfx_bus: int

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	_music_bus = AudioServer.get_bus_index("Music")
	_sfx_bus = AudioServer.get_bus_index("SFX")
	
	# Sync sliders with current bus volumes
	music_slider.value = db_to_linear(AudioServer.get_bus_volume_db(_music_bus))
	sfx_slider.value = db_to_linear(AudioServer.get_bus_volume_db(_sfx_bus))
	
	music_slider.value_changed.connect(_on_music_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	resume_button.pressed.connect(_toggle_pause)
	quit_button.pressed.connect(_on_quit_pressed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_toggle_pause()
		get_viewport().set_input_as_handled()

func _toggle_pause() -> void:
	var paused := !get_tree().paused
	get_tree().paused = paused
	visible = paused
	if paused:
		resume_button.grab_focus()

func _on_music_volume_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(_music_bus, linear_to_db(value))
	AudioServer.set_bus_mute(_music_bus, value <= 0.0)

func _on_sfx_volume_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(_sfx_bus, linear_to_db(value))
	AudioServer.set_bus_mute(_sfx_bus, value <= 0.0)

func _on_quit_pressed() -> void:
	get_tree().paused = false
	SceneTransition.change_scene(main_menu_scene)
