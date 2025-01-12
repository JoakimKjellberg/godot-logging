extends Node3D

@export var set_point_speed_degps: float = 20

#var base: RigidBody3D
var base: Arm
var joint_ground_base: HingeJoint3D
var joint_base_arm1: HingeJoint3D
var joint_arm1_arm2: HingeJoint3D
var arms: Array[Arm]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#base = $Base
	base = Arm.new($Base, 0, 1.5)
	joint_ground_base = $JoinGroundBase
	joint_base_arm1 = $JointBaseArm1
	joint_arm1_arm2 = $JointArm1Arm2
	# TODO: Perhaps unnecessary to have an array, since the joint is custom. And
	#       there will only be two arms...
	arms.append(Arm.new($Arm1, 0, 0.5))
	arms.append(Arm.new($Arm2, 0, 0.5))

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	for arm in arms:
		if arm == arms[0]:
			arm.move(Input.get_axis("decelerate", "accelerate") * delta_s)
			joint_base_arm1.set_param(HingeJoint3D.PARAM_LIMIT_LOWER, arm.set_point_rad)
			joint_base_arm1.set_param(HingeJoint3D.PARAM_LIMIT_UPPER, arm.set_point_rad)
		else:
			arm.move(Input.get_axis("ui_down", "ui_up") * delta_s)
			joint_arm1_arm2.set_param(HingeJoint3D.PARAM_LIMIT_LOWER, arm.set_point_rad)
			joint_arm1_arm2.set_param(HingeJoint3D.PARAM_LIMIT_UPPER, arm.set_point_rad)

	# This works if the angle around Y is limited to [-60,60] deg for Generic6DOFJoint3D. Might be
	# different for HingeJoint3D.
	#base.apply_torque(Vector3(0, 1, 0) * Input.get_axis("turn_right", "turn_left") * 1)
	base.move(Input.get_axis("turn_left", "turn_right") * delta_s)
	joint_ground_base.set_param(HingeJoint3D.PARAM_LIMIT_LOWER, base.set_point_rad)
	joint_ground_base.set_param(HingeJoint3D.PARAM_LIMIT_UPPER, base.set_point_rad)

class Arm:
	var set_point_rad: float
	var set_point_speed_radps: float
	var body: RigidBody3D
	
	func _init(rigidBody: RigidBody3D, init_angle_rad: float = 0, angle_speed_radps: float = 0.35):
		body = rigidBody
		set_point_rad = init_angle_rad
		set_point_speed_radps = angle_speed_radps
	
	func move(directional_delta_s: float):
		set_point_rad += set_point_speed_radps * directional_delta_s
		# Important to turn off sleep, otherwise the hinge can't move the arm after
		# coming to rest. Sleep is automatically activated when the body stops
		# moving.
		body.sleeping = false
