class_name CraneRigid extends Node3D

## The object with which the base of the crane will be connected to and rotate
## on top of.
@export var connected_object: NodePath

var joint_base: HingeJoint3D ## Created dynamically in the ready-function.
@onready var base = $Base
@onready var joint_arm1 = $JointArm1
@onready var joint_arm2 = $JointArm2
@onready var joint_claw_left = $JointClawLeft
@onready var joint_claw_right = $JointClawRight
@onready var joint_claw_base = $JointClawBase

@onready var start_angle_base_arm1 = angle_between_nodes_z($Base, $Arm1)
@onready var start_angle_arm1_arm2 = angle_between_nodes_z($Arm1, $Arm2)
# This angle is inverted because the left claw is rotated 180 deg around the Y axis.
@onready var start_angle_claw_base_claw_left = -angle_between_nodes_x($ClawBase, $ClawLeft)
@onready var start_angle_claw_base_claw_right = angle_between_nodes_x($ClawRight, $ClawBase)
@onready var start_angle_claw_base_arm2 = angle_between_nodes_x($ClawBase, $Arm2)

const ROT_SPEED_radps = deg_to_rad(40)
const ROT_SPEED_ARM2_radps = ROT_SPEED_radps * 1.2
const ROT_SPEED_CLAW_radps = ROT_SPEED_radps * 2.0
const ROT_ACCELERATION_radps2 = deg_to_rad(100)
const ROT_ACCELERATION_CLAW_radps2 = ROT_ACCELERATION_radps2 * 3.0
var rot_velocities_radps = Vector3.ZERO # Just holds 3 velocities. Not a real vector.
var player_in_control = false

func _ready() -> void:
	add_to_group("cranes")
	
	# The joint that connects the base to an object in the Level needs to live
	# in that level. If the joint belongs to either the object or the crane
	# itself, the behavior will be weird. This function creates the joint.
	var parent = get_parent()
	# TODO: No need to be error. The crane just isn't able to rotate, I guess...
	if parent == null:
		push_error("Crane has no parent; cannot create hinge joint.")
		return
	if get_node_or_null(connected_object) == null:
		push_error("connected_object path did not resolve: %s" % connected_object)
		return
	
	joint_base = HingeJoint3D.new()
	# Place it at the cane's local origin in the parent's coordinate space.
	joint_base.global_transform = global_transform
	joint_base.rotate_object_local(Vector3(1, 0, 0), deg_to_rad(90))
	joint_base.node_a = base.get_path()
	joint_base.node_b = connected_object
	joint_base.set_flag(HingeJoint3D.FLAG_ENABLE_MOTOR, true)
	joint_base.set_flag(HingeJoint3D.FLAG_USE_LIMIT, false)
	joint_base.set_param(HingeJoint3D.PARAM_MOTOR_MAX_IMPULSE, 200)
	
	# Need to defer. Adding of the node directly could make the parent refuse
	# it, if it is busy with its own setup.
	parent.call_deferred("add_child", joint_base)

func _physics_process(delta_s: float) -> void:
	var input_base = 0.0
	var input_arm1 = 0.0
	var input_arm2 = 0.0
	var input_claw = 0.0
	var input_claw_rot = 0.0
	
	if player_in_control:
		if not Input.is_action_pressed("camera_free_look"):
			input_base = clamp(Input.get_last_mouse_velocity().x * 0.005, -1, 1)
			input_arm1 = clamp(Input.get_last_mouse_velocity().y * 0.005, -1, 1)
		input_arm2 = Input.get_axis("decelerate", "accelerate")
		input_claw = Input.get_axis("turn_right", "turn_left")
		input_claw_rot = Input.get_axis("secondry_left", "secondary_right")
	
	var acceleration_radps2 = ROT_ACCELERATION_radps2 * delta_s
	var accelerationClaw_radps2 = ROT_ACCELERATION_CLAW_radps2 * delta_s
	if joint_base:
		update_hinge_joint_motor_velocity(joint_base, input_base * ROT_SPEED_radps, acceleration_radps2, 0, 0)
	update_hinge_joint_motor_velocity(joint_arm1, input_arm1 * ROT_SPEED_radps, acceleration_radps2, angle_between_nodes_z($Base, $Arm1), start_angle_base_arm1)
	update_hinge_joint_motor_velocity(joint_arm2, input_arm2 * ROT_SPEED_ARM2_radps, acceleration_radps2, angle_between_nodes_z($Arm1, $Arm2), start_angle_arm1_arm2)
	update_hinge_joint_motor_velocity(joint_claw_left, input_claw * ROT_SPEED_CLAW_radps, accelerationClaw_radps2, -angle_between_nodes_x($ClawBase, $ClawLeft), start_angle_claw_base_claw_left)
	update_hinge_joint_motor_velocity(joint_claw_right, input_claw * ROT_SPEED_CLAW_radps, accelerationClaw_radps2, angle_between_nodes_x($ClawRight, $ClawBase), start_angle_claw_base_claw_right)
	update_6dof_joint_motor_velocity(joint_claw_base, input_claw_rot * ROT_SPEED_CLAW_radps, accelerationClaw_radps2, angle_between_nodes_x($ClawBase, $Arm2), start_angle_claw_base_claw_right)

func update_hinge_joint_motor_velocity(joint: HingeJoint3D, desired_velocity_radps: float, acceleration_radps2: float, current_angle_rad: float, start_angle_rad: float) -> void:
	if joint.get_flag(HingeJoint3D.FLAG_USE_LIMIT):
		var angle_rad = wrap(current_angle_rad - start_angle_rad, -PI, PI)
		# TODO: What could be done is some slow-down-factor when approaching the limits.
		var lower_rad = joint.get_param(HingeJoint3D.PARAM_LIMIT_LOWER)
		var upper_rad = joint.get_param(HingeJoint3D.PARAM_LIMIT_UPPER)
		var current_velocity_radps = joint.get_param(HingeJoint3D.PARAM_MOTOR_TARGET_VELOCITY)
		# TODO: Using this margin is no good, but it gets the job done for now.
		if (current_velocity_radps > 0 and angle_rad > (upper_rad - deg_to_rad(10))) \
				or (current_velocity_radps < 0 and angle_rad < (lower_rad + deg_to_rad(10))):
			desired_velocity_radps = 0
	
	var target_velocity_radps = move_toward(joint.get_param(HingeJoint3D.PARAM_MOTOR_TARGET_VELOCITY), desired_velocity_radps, acceleration_radps2)
	joint.set_param(HingeJoint3D.PARAM_MOTOR_TARGET_VELOCITY, target_velocity_radps)

# TODO: Connect this to 'update_hinge_joint_motor_velocity()' somehow...
func update_6dof_joint_motor_velocity(joint: Generic6DOFJoint3D, desired_velocity_radps: float, acceleration_radps2: float, current_angle_rad: float, start_angle_rad: float) -> void:
	joint.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_MOTOR_TARGET_VELOCITY, desired_velocity_radps)

# If in_control is true, the player can control the crane.
func set_in_control(in_control: bool):
	player_in_control = in_control
	
	if in_control:
		# Set to Captured in order to fetch the speed of the mouse, even if it would
		# have hit the side of the screen. This also hides the mouse pointer.
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

# Returns the global position of where to point the camera.
# Since the root node is a Node3D, it does not move when the rigid bodies move.
func get_camera_pivot() -> Vector3:
	return base.global_position

# Returns the angle between the two nodes, around their local Z axis.
func angle_between_nodes_z(body_a: Node3D, body_b: Node3D) -> float:
	var rel = body_a.global_transform.basis.inverse() * body_b.global_transform.basis
	return atan2(-rel.y.x, rel.x.x)

# Returns the angle between the two nodes, around their local X axis.
func angle_between_nodes_x(body_a: Node3D, body_b: Node3D) -> float:
	var rel = body_a.global_transform.basis.inverse() * body_b.global_transform.basis
	return atan2(-rel.z.y, rel.y.y)
