extends CanvasLayer

enum camera_mode {
	DEFAULT,
	FREELOOK,
	MANUAL,
}

@onready var level_info_container = $LevelInfo
@onready var level_label = $LevelInfo/MarginContainer1/Level
@onready var level_description_label = $LevelInfo/MarginContainer3/Description
@onready var speed_label = $MarginContainer2/Speed
@onready var gear_drive_label = $GearDrive
@onready var gear_neutral_label = $GearNeutral
@onready var gear_reverse_label = $GearReverse
@onready var p_brake_label = $ParkingBrake
@onready var camera_mode_label = $GameHintsBottomCenter/Text

@onready var active_gear_label = gear_neutral_label

func _ready() -> void:
	active_gear_label.add_theme_color_override("font_color", Color.WHITE)
	p_brake_label.add_theme_color_override("font_color", Color.WHITE)

func _process(delta_s: float) -> void:
	pass

func show_level_info(name: String, description: String):
	level_label.text = name
	level_description_label.text = description
	level_info_container.visible = true

func hide_level_info():
	level_info_container.visible = false

func is_level_info_visible() -> bool:
	return level_info_container.visible

func set_speed(speed_mps: float):
	speed_label.text = str(abs(round(speed_mps * 3.6))) + " km/h"

# Displays the active gear.
func set_gear(gear: Vehicle.Gear):
	var label = gear_neutral_label
	match gear:
		Vehicle.Gear.DRIVE:
			label = gear_drive_label
		Vehicle.Gear.REVERSE:
			label = gear_reverse_label
	
	# Clear the current gear before coloring the newly selected one.
	active_gear_label.add_theme_color_override("font_color", Color.BLACK)
	label.add_theme_color_override("font_color", Color.WHITE)
	active_gear_label = label

func set_parking_brake(applied: bool):
	if applied:
		p_brake_label.add_theme_color_override("font_color", Color.RED)
	else:
		p_brake_label.add_theme_color_override("font_color", Color.BLACK)

func set_camera_mode(mode: camera_mode):
	match mode:
		camera_mode.FREELOOK:
			camera_mode_label.text = "Default camera angle [C]"
		camera_mode.MANUAL:
			camera_mode_label.text = "Rotate camera [RMB]"
		camera_mode.DEFAULT:
			camera_mode_label.text = "Rotate camera [Mouse]"
