extends Level

var goal_zone : GoalZone

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	goal_zone = $GoalZoneCar
	print("This is Level TERRAIN")

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	super(delta_s)
	
	var vehicle = get_vehicle()
	
	if goal_zone.fully_contains(vehicle):
		goal_zone.set_success_indication(GoalZone.SuccessLevel.COMPLETE)
	elif goal_zone.overlaps(vehicle):
		goal_zone.set_success_indication(GoalZone.SuccessLevel.PARTIAL)
	else:
		goal_zone.set_success_indication(GoalZone.SuccessLevel.NONE)

# Returns true when all goals of this level has been achieved.
func success() -> bool:
	return (goal_zone.get_success_level() == GoalZone.SuccessLevel.COMPLETE)
