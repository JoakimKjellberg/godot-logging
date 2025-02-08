"""
Assign this script to a connectable trailer in your level.

Needs to have a "HingeJoint3D" named "HingeJoint3D".

Also needs an "Area3D" named "Coupling". In order to only connect to vehicles'
couplings, make sure this coupling only scans the collision layer which those
couplings are in.
"""
class_name Trailer extends VehicleBody3D

@export var hinge_connection : NodePath

var do_connect = false # If true, the trailer coupling will be moved to the vehicle coupling.
var do_couple = false # If true, the joint will be used to couple the trailer and the vehicle.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if (hinge_connection):
		couple_with_node(get_node(hinge_connection))
		print("Trailer connected")
	else:
		decouple()
		print("Trailer NOT connected")
	
	# Will detect collision with any Area3D, which is why it is important that
	# trailer couplings are in a separate layer.
	$Coupling.connect("area_entered", on_trailer_coupling_detected)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("toggle_connection"):
		decouple()
	
	# Now that the trailer has been translated, it can be coupled with the vehicle.
	if do_couple:
		couple_with_node(get_node(hinge_connection))
		do_couple = false

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if do_connect:
		var vehicle_coupling = get_node(hinge_connection).find_child("TrailerCoupling") as Area3D
		var trailer_coupling = $Coupling
		print("distance: ", vehicle_coupling.global_position - trailer_coupling.global_position)
		var distance = vehicle_coupling.global_position - trailer_coupling.global_position
		state.transform = state.transform.translated(distance)
		do_connect = false
		# Coupling them in this step will override the translation in the physics process. That is
		# why we only set a boolean here.
		do_couple = true

# Call this when the trailer's coupling is close to a vehicle's coupling.
func on_trailer_coupling_detected(area: Area3D):
	print("trailer detected! ", area)
	hinge_connection = area.get_parent().get_path()
	do_connect = true

# Connects the trailer to the given node.
func couple_with_node(node: Node):
	$HingeJoint3D.node_a = self.get_path()
	$HingeJoint3D.node_b = node.get_path()

# Disconnects the trailer.
func decouple():
	# If Node A is still connected, the joint will be held in midair.
	$HingeJoint3D.node_a = ""
	$HingeJoint3D.node_b = ""
	
	
