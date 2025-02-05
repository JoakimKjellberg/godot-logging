extends CanvasLayer

@onready var level_label = $MarginContainer1/Level
@onready var speed_label = $MarginContainer2/Speed

func _ready() -> void:
	pass # Replace with function body.

func _process(delta_s: float) -> void:
	pass

func set_level_number(level: int):
	level_label.text = "Level " + str(level)

func set_speed(speed_mps: float):
	speed_label.text = str(abs(round(speed_mps * 3.6))) + " km/h"
