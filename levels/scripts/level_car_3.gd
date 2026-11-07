extends Level

var goal_zone: GoalZone

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	goal_zone = $GoalZone
	goal_zone.set_partial_function(_indicate_partial_success)
	goal_zone.set_complete_function(_indicate_success)

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	super(delta_s)

# Returns the name of this level.
func name() -> String:
	return "Car - Level 3"

# Returns the description for this level.
func description() -> String:
	return "Park both the car and the trailer in the goal zone. " + \
		"The trailer must remain connected for the objective to be fulfilled."

# Returns true when all goals of this level has been achieved.
func success() -> bool:
	return (goal_zone.get_success_level() == GoalZone.SuccessLevel.COMPLETE and \
		get_active_vehicle().get_parking_brake_applied() and \
		get_active_vehicle().get_active_gear() == Vehicle.Gear.NEUTRAL)

func _indicate_partial_success() -> bool:
	return get_active_vehicle().get_connected_trailer() != null and \
		(goal_zone.overlaps(get_active_vehicle()) or \
		goal_zone.overlaps(get_active_vehicle().get_connected_trailer()))
		

func _indicate_success() -> bool:
	return goal_zone.fully_contains(get_active_vehicle()) and \
		goal_zone.fully_contains(get_active_vehicle().get_connected_trailer())
