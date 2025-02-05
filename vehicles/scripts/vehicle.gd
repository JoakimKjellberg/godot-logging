"""
Assign this script to a drivable vehicle in your level.

Needs to have a Node3D named "CameraPosition".
"""
class_name Vehicle extends VehicleBody3D

@export var wheel_angle_max_deg: float = 23 ## Degrees.
@export var steer_angle_rate_degps: float = 170 ## Degrees per second.
@export var engine_force_max_N: float = 1500 ## Car: 1500 N. Truck-semi: 5000 N.
# TODO: Find out what value this brake is to be given in.
@export var brake_force_max_X: float = 30 ## Unit is still unkown!

var player_in_control = true
#var trailer_coupling: Area3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	"""var trailer_coupling_path = "TrailerCoupling"
	if has_node(trailer_coupling_path):
		trailer_coupling = get_node(trailer_coupling_path)
		trailer_coupling.connect("area_entered", on_trailer_coupling_detected)"""

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	var input_turn_axis = 0
	var input_accelerate_axis = 0
	var input_brake_switch = 0
	
	if player_in_control:
		input_turn_axis = Input.get_axis("turn_right", "turn_left")
		input_accelerate_axis = Input.get_axis("decelerate", "accelerate")
		input_brake_switch = int(Input.is_action_pressed("hand_brake"))
	
	var steer_angle_target_rad = input_turn_axis * deg_to_rad(wheel_angle_max_deg)
	var steer_angle_rad = lerp(steering, steer_angle_target_rad, deg_to_rad(steer_angle_rate_degps) * delta_s)
	
	var engine_force_N = input_accelerate_axis * engine_force_max_N
	
	# Translate local variables to vehicle body
	engine_force = engine_force_N
	brake = brake_force_max_X * input_brake_switch
	steering = steer_angle_rad

"""func on_trailer_coupling_detected():
	print("trailer detected!")"""

# Returns the velocity. Positive when driving forward (Z+).
func get_velocity_mps() -> float:
	return linear_velocity.dot(global_transform.basis.z)

# If in_control is true, the player can control the crane.
# TODO: Move this to some base class or similar... Interface??
func set_in_control(in_control: bool):
	player_in_control = in_control
