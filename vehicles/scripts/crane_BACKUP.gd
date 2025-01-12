# BACKUP from before I moved stuff out from crane to crane_arm.
extends Node3D

@export var set_point_speed_degps : float = 30.0 ## degrees per second

var set_point_arm1_deg = 0
var base : RigidBody3D
var arm1 : RigidBody3D
var joint_base_arm1 : Generic6DOFJoint3D
var set_point_limit_arm1_min_deg = 0
var set_point_limit_arm1_max_deg = 0

var control_error_prev_deg = 0 # TODO: Rename this to something nice.
var control_error_integrated_deg = 0
var control_coef_P = 700;
var control_coef_I = 3;
var control_coef_D = 15000;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	base = $Base
	arm1 = $Arm1
	joint_base_arm1 = $JointArm1Base
	# Use the current rotation as the set point.
	set_point_arm1_deg = arm1.rotation_degrees.x
	# Use the joint's limits as limits for the set point.
	set_point_limit_arm1_min_deg = rad_to_deg(joint_base_arm1.get_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT)) + 3
	set_point_limit_arm1_max_deg = rad_to_deg(joint_base_arm1.get_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT)) - 3
	# Set controller values.
	control_error_prev_deg = set_point_arm1_deg

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	# Control the base.
	base.apply_torque(Vector3(0, 1, 0) * Input.get_axis("turn_right", "turn_left") * 5)
	
	# Update set point.
	set_point_arm1_deg += Input.get_axis("decelerate", "accelerate") * set_point_speed_degps * delta_s
	set_point_arm1_deg = clamp(set_point_arm1_deg, set_point_limit_arm1_min_deg, set_point_limit_arm1_max_deg)
	
	control_arm(delta_s)

# TODO: Make this function generic, for any arm.
func control_arm(delta_s: float) -> void:	
	# Calculate controller states.
	var control_error_deg = set_point_arm1_deg - arm1.rotation_degrees.x
	var control_error_derivative_degps = control_error_deg - control_error_prev_deg
	control_error_integrated_deg += control_error_deg
	control_error_prev_deg = control_error_deg
	#print(set_point_arm1_deg, " | ", control_error_deg)
	
	# Apply torque.
	#arm1.apply_torque(Vector3(1, 0, 0) * ( # Apply in global
	arm1.apply_torque(arm1.transform.basis.x * ( # Apply in local
		control_coef_P * control_error_deg +
		control_coef_I * control_error_integrated_deg +
		control_coef_D * control_error_derivative_degps
		) * delta_s)
	
	"""
	const angular_limit_margin_rad = deg_to_rad(2.0)
	joint_base_arm1.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, deg_to_rad(-set_point_arm1_deg) - angular_limit_margin_rad)
	joint_base_arm1.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, deg_to_rad(-set_point_arm1_deg) + angular_limit_margin_rad)
	print("set: ", set_point_arm1_deg, ", cur: ", arm1.rotation_degrees.x)
	"""
	#base.apply_torque(Vector3(0, min(2, Input.get_last_mouse_velocity().x * 1), 0))
	#arm1.rotate_y(Input.get_last_mouse_velocity().x * 0.01)
	#arm1.rotation.y = Input.get_last_mouse_velocity().x * 0.0001
	#rotation.y = Input.get_last_mouse_velocity().x * 0.0001
	#base.rotate_y(deg_to_rad(-set_point_arm1_deg))
	#print(Input.get_last_mouse_screen_velocity().x)
	#print(Input.get_last_mouse_velocity().x)
