extends Level

var goal_zone: GoalZone

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	goal_zone = $GoalZoneCar
	goal_zone.set_partial_function(func(): return goal_zone.overlaps(get_active_vehicle()))
	goal_zone.set_complete_function(func(): return goal_zone.fully_contains(get_active_vehicle()))
	print("This is Level TERRAIN")

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	super(delta_s)

# Returns the name of this level.
func name() -> String:
	return "Intro"

# Returns the description for this level.
func description() -> String:
	return "Welcome!\nUse the mouse to look around.\n\nPress Space to start driving."

# Returns true when all goals of this level has been achieved.
func success() -> bool:
	return (goal_zone.get_success_level() == GoalZone.SuccessLevel.COMPLETE and \
		get_active_vehicle().get_parking_brake_applied() and \
		get_active_vehicle().get_active_gear() == Vehicle.Gear.NEUTRAL)
