extends Level

@onready var goal_zone_trailer = $GoalZoneTrailer
@onready var goal_zone_truck = $GoalZoneTruck
@onready var trailer = $TrailerTwoAxles

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	goal_zone_trailer.set_partial_function(_indicate_partial_success_trailer)
	goal_zone_trailer.set_complete_function(_indicate_success_trailer)
	goal_zone_truck.set_partial_function(_indicate_partial_success_truck)
	goal_zone_truck.set_complete_function(_indicate_success_truck)

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	super(delta_s)

# Returns the name of this level.
func name() -> String:
	return "Semi-trailer - Level 3"

# Returns the description for this level.
func description() -> String:
	return "Park this trailer between the other two. Then come back and " + \
		"park the truck.\n\nTo disconnect the trailer, click the left " + \
		"mouse button."

# Returns true when all goals of this level has been achieved.
func success() -> bool:
	return goal_zone_trailer.get_success_level() == GoalZone.SuccessLevel.COMPLETE and \
		goal_zone_truck.get_success_level() == GoalZone.SuccessLevel.COMPLETE and \
		get_active_vehicle().get_parking_brake_applied() and \
		get_active_vehicle().get_active_gear() == Vehicle.Gear.NEUTRAL

func _indicate_partial_success_trailer() -> bool:
	return goal_zone_trailer.overlaps(trailer)

func _indicate_success_trailer() -> bool:
	return goal_zone_trailer.fully_contains(trailer)

func _indicate_partial_success_truck() -> bool:
	return goal_zone_truck.overlaps(get_active_vehicle())

func _indicate_success_truck() -> bool:
	return goal_zone_truck.fully_contains(get_active_vehicle())
