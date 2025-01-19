extends CanvasLayer

@onready var level_label = $MarginContainer1/Level
@onready var speed_label = $MarginContainer2/Speed

func _ready() -> void:
	pass # Replace with function body.

func _process(delta_s: float) -> void:
	pass

func setLevelNumber(level: int):
	level_label.text = "Level " + str(level)

func setSpeed(speed_mps: float):
	speed_label.text = str(floor(speed_mps * 3.6)) + " km/h"
