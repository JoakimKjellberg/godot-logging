"""
Connect this script (or an inherited one) to the root of your level.

Create a new scene representing your level. Then create a script which inherits
from this one, and connect it to the root of your level.
"""
class_name Level extends Node3D

signal level_finished

var _vehicle : Node3D # The drivable vehicle on this level.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Find the vehicle in this level.
	for child in get_children():
		if child is Vehicle:
			_vehicle = child
			break

	print("New level ready")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func get_vehicle() -> Node3D:
	return _vehicle

# Returns all nodes which the player can "use", such as vehicles, trailers and
# cranes.
func get_all_vehicle_related_nodes() -> Array[Node]:
	# Recursive search is not needed in most cases, since it won't find
	# anything more.
	var nodes = find_children("", "Vehicle", false)
	nodes.append_array(find_children("", "Trailer", false))
	# All character bodies, by definition, are (should be) controlled by the
	# player.
	nodes.append_array(find_children("", "CharacterBody3D", true))
	
	return nodes
