"""
Connect this script (or an inherited one) to the root of your level.

Create a new scene representing your level. Then create a script which inherits
from this one, and connect it to the root of your level.
"""
class_name Level extends Node3D

signal level_finished # Emitted when the all the goals have been achieved.
signal level_failed # Emitted when the objectives of the level have failed.

var _success_prev = false
var _fail_prev = false
var _active_node : Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Find the vehicle in this level.
	for child in get_children():
		if child is Vehicle:
			_active_node = child
			break

	print("New level ready")

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	# Make sure the signal is emitted only on a positive flank.
	if success() and not _success_prev:
		_success_prev = true
		level_finished.emit()
	elif fail() and not _fail_prev:
		_fail_prev = true
		level_failed.emit()

# Returns the name of this level.
# To be overloaded by any level that extends this class.
func name() -> String:
	return "UNKNOWN"

# Returns the description for this level.
# To be overloaded by any level that extends this class.
func description() -> String:
	return "I KNOW NOTHING"

# Returns true when all goals of the level have been achieved.
# To be overloaded by any level that extends this class.
func success() -> bool:
	return false

# Returns true when the objectives of the level have failed.
# To be overloaded by any level that extends this class.
func fail() -> bool:
	return false

# Allows the user to control the currently active node.
func enable_controls_for_active_node(enable: bool) -> void:
	_active_node.set_in_control(enable)

# Returns the node which the player is currently focused on. If no node is
# active, null is returned.
func get_active_node() -> Node3D:
	return _active_node

# Returns the active node as a vehicle, if it is a vehicle. Otherwise, null is
# returned.
func get_active_vehicle() -> Vehicle:
	if _active_node is Vehicle:
		return _active_node as Vehicle
	return null

# Returns all nodes which the player can control, such as vehicles and cranes.
func get_all_controllable_nodes() -> Array[Node]:
	var nodes = find_children("", "Vehicle", false)
	nodes.append_array(find_children("", "CraneRigid", false))
	
	return nodes

# Returns all physics bodies which make up vehicles, trailers and cranes, which
# could potentially collide with the camera's spring arm and should therefore be
# ignored.
func get_all_camera_ignored_nodes() -> Array[PhysicsBody3D]:
	var ignored: Array[PhysicsBody3D] = []

	var nodes: Array[Node] = get_tree().get_nodes_in_group("vehicles")
	nodes.append_array(get_tree().get_nodes_in_group("trailers"))
	nodes.append_array(get_tree().get_nodes_in_group("cranes"))

	for node in nodes:
		if node is PhysicsBody3D:
			ignored.append(node)

		for child in node.find_children("*", "PhysicsBody3D", true, false):
			ignored.append(child)

	return ignored

# Switches control to the next controllable node in the list.
func switch_active_node() -> void:
	var controllable_nodes = get_all_controllable_nodes()
	assert(len(controllable_nodes) > 0, "There are no controllable nodes in this level.")
	
	# Find the next node in the list.
	var new_node_index = 0
	for i in range(len(controllable_nodes)):
		var node = controllable_nodes[i]
		if node == _active_node:
			new_node_index = wrapi(i + 1, 0, len(controllable_nodes))
			break
	
	# Update the active node.
	_active_node = controllable_nodes[new_node_index]
