extends Level

@onready var goal_zone = $GoalZone
@onready var trailer1 = $TrailerTwoAxles1
@onready var trailer2 = $TrailerTwoAxles2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	goal_zone.set_partial_function(_indicate_partial_success)
	goal_zone.set_complete_function(_indicate_success)

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	super(delta_s)

# Returns the name of this level.
func name() -> String:
	return "Semi-trailer - Level 2"

# Returns the description for this level.
func description() -> String:
	return "Pick up a trailer and park it in the marked area."

# Returns true when all goals of this level has been achieved.
func success() -> bool:
	return goal_zone.get_success_level() == GoalZone.SuccessLevel.COMPLETE and \
		get_active_vehicle().get_parking_brake_applied() and \
		get_active_vehicle().get_active_gear() == Vehicle.Gear.NEUTRAL

func _indicate_partial_success() -> bool:
	return goal_zone.overlaps(trailer1) or goal_zone.overlaps(trailer2)

func _indicate_success() -> bool:
	return goal_zone.fully_contains(trailer1) or goal_zone.fully_contains(trailer2)
