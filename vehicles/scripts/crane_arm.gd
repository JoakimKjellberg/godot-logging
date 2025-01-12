extends RigidBody3D
class_name CraneArm

@export var set_point_speed_degps : float = 30.0 ## degrees per second

var set_point_rad : float
var set_point_speed_radps : float

var control_error_prev_rad = 0
var control_error_integrated_rad = 0

var control_coef_P = 700 * 180/PI;
var control_coef_I = 3 * 180/PI;
var control_coef_D = 15000 * 180/PI;

var set_point_limit_min_rad : float
var set_point_limit_arm1_max_rad : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Convert data from editor.
	set_point_speed_radps = deg_to_rad(set_point_speed_degps)
	# Use the current rotation as the set point.
	set_point_rad = rotation.x
	# Use the joint's limits as limits for the set point.

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	# Calculate controller states.
	var control_error_rad = set_point_rad - rotation.x
	var control_error_derivative_radps = control_error_rad - control_error_prev_rad
	control_error_integrated_rad += control_error_rad
	control_error_prev_rad = control_error_rad
	#print(set_point_rad, " | ", control_error_rad)
	
	# Apply torque.
	#apply_torque(Vector3(1, 0, 0) * ( # Apply in global
	apply_torque(transform.basis.x * ( # Apply in local
		control_coef_P * control_error_rad +
		control_coef_I * control_error_integrated_rad +
		control_coef_D * control_error_derivative_radps
		) * delta_s)
	
	"""
	const angular_limit_margin_rad = deg_to_rad(2.0)
	joint_base_arm1.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, deg_to_rad(-set_point_rad) - angular_limit_margin_rad)
	joint_base_arm1.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, deg_to_rad(-set_point_rad) + angular_limit_margin_rad)
	print("set: ", set_point_rad, ", cur: ", rotation.x)
	"""
	#base.apply_torque(Vector3(0, min(2, Input.get_last_mouse_velocity().x * 1), 0))
	#rotate_y(Input.get_last_mouse_velocity().x * 0.01)
	#rotation.y = Input.get_last_mouse_velocity().x * 0.0001
	#rotation.y = Input.get_last_mouse_velocity().x * 0.0001
	#base.rotate_y(deg_to_rad(-set_point_arm1_deg))
	#print(Input.get_last_mouse_screen_velocity().x)
	#print(Input.get_last_mouse_velocity().x)

func move_set_point(directional_delta_s : float):
	set_point_rad += set_point_speed_radps * directional_delta_s
	set_point_rad = clamp(set_point_rad, set_point_limit_min_rad, set_point_limit_arm1_max_rad)

func set_angle_limits(min_rad : float, max_rad : float):
	set_point_limit_min_rad = min_rad
	set_point_limit_arm1_max_rad = max_rad
