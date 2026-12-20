extends CanvasLayer

@onready var integrity_bar := $PlanetIntegrityBar
@onready var bar_label := $PlanetIntegrityBar/BarLabel
@onready var yellow_bar := $YellowBarRoundGlossLarge
@onready var red_crosshair := $Redcrosshair


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	yellow_bar.hide()
	red_crosshair.hide()

var damage_tween: Tween

func set_planet_integrity(value: float) -> void:
	# Trigger flash only if integrity decreased (took damage)
	if value < integrity_bar.value:
		flash_damage()
	
	integrity_bar.value = value
	bar_label.text = str(round(integrity_bar.value)) + "%" # round() keeps the % text clean

func flash_damage() -> void:
	# Kill any active flash tween so rapid ticks restart cleanly
	if damage_tween and damage_tween.is_running():
		damage_tween.kill()
	
	# Snap instantly to red
	integrity_bar.modulate = Color(1.5, 0.2, 0.2, 1.0) # Values > 1.0 make it pop brighter
	
	# Fade back to normal color over 0.2 seconds
	damage_tween = create_tween()
	damage_tween.tween_property(integrity_bar, "modulate", Color.WHITE, 0.2)

func set_kaiju_count(count:int) -> void:
	$ButtonSquareHeaderNotchRectangle/KaijuCount.text = str(count)

func set_active_kaiju_count(count:int) -> void:
	$ButtonSquareHeaderNotchRectangle/KaijuCount2.text = str(count)

func set_laser_indicator(is_on : bool) -> void:
	if is_on:
		red_crosshair.show()
		yellow_bar.hide()
	else:
		red_crosshair.hide()
		yellow_bar.show()
