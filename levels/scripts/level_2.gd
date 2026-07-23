extends Level

@onready var truck = $"truck-VehicleBody3D"
@onready var truck_load_position =$"truck-VehicleBody3D/LoadPosition"
@onready var crane = $CraneRigid

var truck_rotation_y = 0 # The rotation in the previous frame.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	print("This is Level 2")
	truck_rotation_y = truck.global_rotation.y

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	super(delta_s)

# Returns the name of this level.
func name() -> String:
	return "Test 2"

# Returns the description for this level.
func description() -> String:
	return "Press Ctrl to switch between truck and crane.\nUse WSAD and the mouse to control the crane.\n\n" + \
		"Mouse button 1 or Q attaches and releases the objects.\n" + \
		"Hold Mouse button 2 to control the camera."
