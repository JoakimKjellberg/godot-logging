extends Node3D

var set_point_arm1_deg = 0
var base : RigidBody3D
var arm1 : CraneArm
var arm2 : CraneArm
var joint_base_arm1 : Generic6DOFJoint3D
var joint_arm1_arm2 : Generic6DOFJoint3D

var old_set_point_rad: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	base = $Base
	arm1 = $Arm1
	arm2 = $Arm2
	joint_base_arm1 = $JointBaseArm1
	joint_arm1_arm2 = $JointArm1Arm2
	
	# Use the joint's limits as angluar limits.
	arm1.set_angle_limits(
		joint_base_arm1.get_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT) + deg_to_rad(3),
		joint_base_arm1.get_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT) - deg_to_rad(3))
	arm2.set_angle_limits(
		joint_arm1_arm2.get_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT) + deg_to_rad(3),
		joint_arm1_arm2.get_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT) - deg_to_rad(3))

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	# Control the base.
	base.apply_torque(Vector3(0, 1, 0) * Input.get_axis("turn_right", "turn_left") * 5)
	
	# Control Arm 1.
	arm1.move_set_point(Input.get_axis("decelerate", "accelerate") * delta_s)
	# Control Arm 2.
	arm2.move_set_point(Input.get_axis("ui_down", "ui_up") * delta_s)
	old_set_point_rad = arm2.set_point_rad
	arm2.set_point_rad = old_set_point_rad + arm1.set_point_rad
