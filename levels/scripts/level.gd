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
var _controlled_node : Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Find the vehicle in this level.
	for child in get_children():
		if child is Vehicle:
			_controlled_node = child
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

# Returns the node which the player currently controlles. If no node is being
# controlled, null is returned.
func get_controlled_node() -> Node3D:
	return _controlled_node

# Returns the controlled node as a vehicle, if it is a vehicle. Otherwise, null
# is returned.
func get_vehicle() -> Vehicle:
	if _controlled_node is Vehicle:
		return _controlled_node as Vehicle
	return null

# Returns all nodes which the player can "use", such as vehicles, trailers and
# cranes.
func get_all_controllable_nodes() -> Array[Node]:
	# Recursive search is not needed in most cases, since it won't find
	# anything more.
	var nodes = find_children("", "Vehicle", false)
	nodes.append_array(find_children("", "Trailer", false))
	
	var cranes = find_children("", "CraneRigid", false)
	for crane in cranes:
		nodes.append_array(crane.get_children())
		print("Children: ", crane.get_children())
	
	return nodes
