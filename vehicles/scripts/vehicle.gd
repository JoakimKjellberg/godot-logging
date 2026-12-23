"""
Assign this script to a drivable vehicle in your level.

If the vehicle contains a CameraPivot (Marker3D), its position will be returned
as this vehicle's camera pivot.
"""
class_name Vehicle extends VehicleBody3D

enum Gear {DRIVE, NEUTRAL, REVERSE}
const STANDSTILL_SPEED_mps = 0.1

@export var wheel_angle_max_deg: float = 23 ## Degrees.
@export var steer_angle_rate_degps: float = 170 ## Degrees per second.
@export var engine_force_max_N: float = 1500 ## Car: 1500 N. Truck-semi: 5000 N.
# TODO: Find out what value this brake is to be given in.
@export var brake_force_max_X: float = 30 ## Unit is still unkown!

var player_in_control = false
var gear = Gear.NEUTRAL
var p_brake_applied = true
#var trailer_coupling: Area3D
var connected_trailer: Trailer

@onready var camera_pivot = $CameraPivot

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("vehicles")
	
	"""var trailer_coupling_path = "TrailerCoupling"
	if has_node(trailer_coupling_path):
		trailer_coupling = get_node(trailer_coupling_path)
		trailer_coupling.connect("area_entered", on_trailer_coupling_detected)"""

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	var input_turn_axis = 0.0
	var input_accelerate_axis = 0.0
	var input_accelerate_switch = false
	var input_decelerate_switch = false
	var input_brake_switch = false
	
	if player_in_control:
		input_turn_axis = Input.get_axis("turn_right", "turn_left")
		input_accelerate_axis = Input.get_axis("decelerate", "accelerate")
		# TODO: If the accelerate_axis were to be an analog stick, the logic for
		#       the accelerate_switch and decelerate_switch would (probably)
		#       have to be updated.
		input_accelerate_switch = Input.is_action_just_pressed("accelerate")
		input_decelerate_switch = Input.is_action_just_pressed("decelerate")
		input_brake_switch = Input.is_action_just_pressed("hand_brake")
	
	var steer_angle_target_rad = input_turn_axis * deg_to_rad(wheel_angle_max_deg)
	var steer_angle_rad = lerp(steering, steer_angle_target_rad, deg_to_rad(steer_angle_rate_degps) * delta_s)
	
	# Toggle P brake if button is pressed.
	if input_brake_switch:
		p_brake_applied = !p_brake_applied
	
	match gear:
		Gear.NEUTRAL:
			engine_force = 0
			brake = 0
			
			if input_accelerate_switch:
				gear = Gear.DRIVE
				engine_force = input_accelerate_axis * engine_force_max_N
				p_brake_applied = false # FIXME: Release slowly to start in a hill...?
			elif input_decelerate_switch:
				gear = Gear.REVERSE
				engine_force = input_accelerate_axis * engine_force_max_N
				p_brake_applied = false # FIXME: Release slowly to start in a hill...?
		Gear.DRIVE, Gear.REVERSE:
			if engine_force == 0 and abs(get_velocity_mps()) <= STANDSTILL_SPEED_mps:
				gear = Gear.NEUTRAL
				p_brake_applied = true
			
			# Accelerate
			if (gear == Gear.DRIVE and input_accelerate_axis > 0) or \
					(gear == Gear.REVERSE and input_accelerate_axis < 0):
				engine_force = input_accelerate_axis * engine_force_max_N
				brake = 0
			# Brake
			elif (gear == Gear.DRIVE and input_accelerate_axis < 0) or \
					(gear == Gear.REVERSE and input_accelerate_axis > 0):
				engine_force = 0
				brake = abs(input_accelerate_axis) * brake_force_max_X
			# Coast
			else:
				engine_force = 0
				brake = 0
	
	# Translate local variables to vehicle body
	steering = steer_angle_rad
	if p_brake_applied:
		brake = brake_force_max_X

"""func on_trailer_coupling_detected():
	print("trailer detected!")"""

# Returns the velocity. Positive when driving forward (Z+).
func get_velocity_mps() -> float:
	return linear_velocity.dot(global_transform.basis.z)

# Returns the active gear.
func get_active_gear() -> Gear:
	return gear

# Returns true if the parking brake is applied.
func get_parking_brake_applied() -> bool:
	return p_brake_applied

# If in_control is true, the player can control the vehicle.
func set_in_control(in_control: bool):
	player_in_control = in_control

func is_player_in_control() -> bool:
	return player_in_control

## Set trailer to null to signal that it has been disconnected.
func notify_trailer_connected(trailer: Trailer) -> void:
	connected_trailer = trailer

## Returns the trailer that is connected, or null if there is none.
func get_connected_trailer() -> Trailer:
	return connected_trailer

# Returns the global position of where to point the camera. Valid only if
# 'has_camera_pivot()' returns true.
func get_camera_pivot() -> Vector3:
	if !has_camera_pivot():
		return Vector3.ZERO
	return camera_pivot.global_position

# Returns true if this vehicle has a camera pivot node.
func has_camera_pivot() -> bool:
	return camera_pivot != null
