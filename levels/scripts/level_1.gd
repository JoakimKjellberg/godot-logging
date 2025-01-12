extends Level

var goal_zone: GoalZone

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	print("This is Level 1")
	goal_zone = $GoalZoneCar

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	super(delta_s)
	
	# TODO: The body and the logic below depends on what the mission is.
	var body = $"car-VehicleBody3D"
	
	if goal_zone.fully_contains(body):
		goal_zone.set_success_indication(GoalZone.SuccessLevel.COMPLETE)
		# TODO: Either introduce a timer where the goal needs to stay completed,
		#       or make the base level show some "success!" screen, while keeping the level visible.
		level_finished.emit()
	elif goal_zone.overlaps(body):
		goal_zone.set_success_indication(GoalZone.SuccessLevel.PARTIAL)
	else:
		goal_zone.set_success_indication(GoalZone.SuccessLevel.NONE)
