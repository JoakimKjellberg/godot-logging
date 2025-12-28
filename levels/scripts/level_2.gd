extends Level

var vehicle_controlled = 0
var truck_rotation_y = 0 # The rotation in the previous frame.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	print("This is Level 2")
	truck_rotation_y = $"truck-VehicleBody3D".global_rotation.y

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	super(delta_s)
	
	# Make the crane follow the truck.
	$Crane.global_position = $"truck-VehicleBody3D/LoadPosition".global_position
	# Copy only x and z rotation. y is copied below.
	$Crane.global_rotation.x = $"truck-VehicleBody3D/LoadPosition".global_rotation.x
	$Crane.global_rotation.z = $"truck-VehicleBody3D/LoadPosition".global_rotation.z

	var diff_rad = $"truck-VehicleBody3D".global_rotation.y - truck_rotation_y
	truck_rotation_y = $"truck-VehicleBody3D".global_rotation.y
	if diff_rad != 0:
		$Crane.global_rotation.y += diff_rad

	# TODO: It would be nice if this was more generic across levels... The "camera_angle_offset" in
	#       game.gd should also be reset to zero when switching nodes like this.
	if Input.is_action_just_pressed("change_vehicle"):
		if vehicle_controlled == 0:
			$Crane.set_in_control(true)
			$"truck-VehicleBody3D".set_in_control(false)
			vehicle_controlled = 1
			_controlled_node = $Crane
		else:
			$Crane.set_in_control(false)
			$"truck-VehicleBody3D".set_in_control(true)
			vehicle_controlled = 0
			_controlled_node = $"truck-VehicleBody3D"

# Returns the name of this level.
func name() -> String:
	return "Test 2"

# Returns the description for this level.
func description() -> String:
	return "Press Ctrl to switch between truck and crane.\nUse WSAD and the mouse to control the crane.\n\n" + \
		"Mouse button 1 or Q attaches and releases the objects.\n" + \
		"Hold Mouse button 2 to control the camera."
