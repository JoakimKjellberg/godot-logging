"""
Assign this script to a connectable trailer (Node3D). Inside the Node3D, which is the root of the
scene.

Important: The body must have the trailer_physics.gd script assigned to it, in order for the call to
'integrate_forces' to work.
"""
class_name Trailer extends Node3D

enum support_direction {UP, DOWN, STOP}

## Path to the vehicle which this trailer is connected to. Leave empty if not connected.
@export var hinge_connection : NodePath

## Detects when coupling should start. In order to only connect to vehicles'
## couplings, make sure this coupling only scans the collision layer which those
## couplings are in (Collision -> Mask).
@onready var trailer_coupling : Area3D = $Body/Coupling
## Joint that connects the trailer to the vehicle.
@onready var hinge_joint : Generic6DOFJoint3D = $Body/HingeJoint
## The leg that pushes the trailer up (Y direction) when not connected to
## anything.
@onready var support_leg : RigidBody3D = $SupportLeg
## The joint that connects the support leg to the vehicle body. Must push down
## in the Y direction.
@onready var support_joint : Generic6DOFJoint3D = $SupportJoint # TODO: Is SlidingJoint3D enough?
## The physics body that make up the trailer.
@onready var body : VehicleBody3D = $Body
## Relative position of the support leg.
@onready var initial_support_height = get_support_height()

var do_teleport_trailer_to_coupling_pos_next_tick = false
var do_couple_hinge_to_node_next_tick = false
# TODO: Can these be connected to an editor-input?
# TODO: Add some info about a support leg shall be designed as in the down-position.
var support_delta_distance_up = 0.24
var support_move_speed_mps = 0.3
var support_state = support_direction.DOWN

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("trailers")
	
	print("Initial support height: ", initial_support_height)
	
	if has_node(hinge_connection):
		do_teleport_trailer_to_coupling_pos_next_tick = true
		print("Trailer connected")
	else:
		decouple()
		print("Trailer NOT connected")
	
	if trailer_coupling:
		# Will detect collision with any Area3D, which is why it is important that
		# trailer couplings are in a separate layer.
		trailer_coupling.connect("area_entered", on_trailer_coupling_detected)
	
	if support_leg:
		# This is required to get get_contact_count() to work.
		support_leg.set_contact_monitor(true)
		support_leg.set_max_contacts_reported(1)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if is_node_being_controlled(hinge_connection) and Input.is_action_just_pressed("toggle_connection"):
		start_decoupling()
	
	# Now that the trailer has been translated, it can be coupled with the vehicle.
	if do_couple_hinge_to_node_next_tick:
		couple_with_node(get_node(hinge_connection))
	
	# A trailer with support leg is to be decoupled when its leg rests on something.
	# If no support leg, it shall be decoupled directly.
	if has_node(hinge_connection) and \
			not do_teleport_trailer_to_coupling_pos_next_tick and \
			support_state == support_direction.DOWN and \
			(not support_leg or support_leg.get_contact_count() > 0):
		decouple()

func _physics_process(_delta: float) -> void:
	if not support_leg or not support_joint:
		return
	
	# Handle the support
	# TODO: Clean this up a bit. Its own function perhaps?
	var y_max = initial_support_height + support_delta_distance_up
	var y_min = initial_support_height
	var speed_mps = 0.0
	
	match support_state:
		support_direction.UP:
			speed_mps = support_move_speed_mps
			if get_support_height() >= y_max:
				speed_mps = 0.0
		support_direction.DOWN:
			speed_mps = -support_move_speed_mps
			if get_support_height() <= y_min:
				speed_mps = 0.0

	#print("trailer support height: ", get_support_height(), ", y_min: ", y_min)

	if support_joint:
		support_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_MOTOR, true)
		support_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_MOTOR_TARGET_VELOCITY, speed_mps)

# '_integrate_forces' is not available for Node3D, so this is a wrapper which must be called from
# the VehicleBody3D child, that is the body of the trailer.
func integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if do_teleport_trailer_to_coupling_pos_next_tick:
		var vehicle_coupling = get_node(hinge_connection).find_child("TrailerCoupling") as Area3D
		print("distance: ", vehicle_coupling.global_position - trailer_coupling.global_position)
		var distance = vehicle_coupling.global_position - trailer_coupling.global_position
		state.transform = state.transform.translated(distance)
		do_teleport_trailer_to_coupling_pos_next_tick = false
		# Coupling them in this step will override the translation in the physics process. That is
		# why we only set a boolean here.
		do_couple_hinge_to_node_next_tick = true

# Call this when the trailer's coupling is close to a vehicle's coupling.
func on_trailer_coupling_detected(area: Area3D) -> void:
	print("trailer detected! ", area)
	hinge_connection = area.get_parent().get_path()
	do_teleport_trailer_to_coupling_pos_next_tick = true

# Connects the trailer to the given node.
func couple_with_node(node: Node) -> void:
	if not hinge_joint:
		return
	
	hinge_joint.node_a = body.get_path()
	hinge_joint.node_b = node.get_path()
	
	if node.has_method("notify_trailer_connected"):
			node.notify_trailer_connected(self)
	
	support_state = support_direction.UP
	do_couple_hinge_to_node_next_tick = false

func start_decoupling() -> void:
	support_state = support_direction.DOWN

# Disconnects the trailer.
func decouple() -> void:
	if not hinge_joint:
		return
	
	# If Node A is still connected, the joint will be held in midair.
	hinge_joint.node_a = ""
	hinge_joint.node_b = ""
	
	var node = get_node(hinge_connection)
	if node and node.has_method("notify_trailer_connected"):
			node.notify_trailer_connected(null)
	
	hinge_connection = NodePath()
	#support_state = support_direction.DOWN

# Returns true if the player is in control of the node.
# TODO: This must be made "recursive" when trailers can connect to eachother.
func is_node_being_controlled(node_path: NodePath) -> bool:
	var node = get_node(node_path)
	return node and node.has_method("is_player_in_control") and node.is_player_in_control()

# Returns the distance between trailer and support leg.
func get_support_height() -> float:
	if not support_leg:
		return 0
	
	var base_pos := body.global_transform.origin
	var leg_pos := support_leg.global_transform.origin
	var axis := body.global_transform.basis.y.normalized()
	return (leg_pos - base_pos).dot(axis)
