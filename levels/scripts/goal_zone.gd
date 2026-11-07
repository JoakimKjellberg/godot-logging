@tool
extends Node
class_name GoalZone

enum SuccessLevel {
	NONE,
	PARTIAL,
	COMPLETE,
}

@onready var floor = $Floor
@onready var area_inside = $Inside/Box
@onready var area_north = $Perimeter/North
@onready var area_east = $Perimeter/East
@onready var area_south = $Perimeter/South
@onready var area_west = $Perimeter/West

#@export_range(0.1, 10.0, 0.1, "or_greater", "suffix:m")
@export var length = 5.2:
	set(new_length_m):
		length = new_length_m
		if Engine.is_editor_hint():
			_update_size(length, width)
@export var width = 2.5:
	set(new_width_m):
		width = new_width_m
		if Engine.is_editor_hint():
			_update_size(length, width)

var _success_level = SuccessLevel.NONE
var _callback_partial: Callable
var _callback_complete: Callable
var original_floor_color: Color

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	original_floor_color = $Floor.get_surface_override_material(0).albedo_color
	print("floor: ", floor.mesh.size)
	print("area_inside: ", area_inside.shape.size)
	print("area_north: ", area_north.shape.size)
	print("area_east: ", area_east.shape.size)
	print("area_south: ", area_south.shape.size)
	print("area_west: ", area_west.shape.size)
	_update_size(length, width)

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	if _callback_complete and _callback_complete.call():
		set_success_indication(SuccessLevel.COMPLETE)
	elif _callback_partial and _callback_partial.call():
		set_success_indication(SuccessLevel.PARTIAL)
	else:
		set_success_indication(SuccessLevel.NONE)

# Returns true if the given body is completely inside the goal zone.
# If body is null, false is returned.
func fully_contains(body: Node3D):
	var body_on_perimeter = _overlaps_area(body, $Perimeter)
	return overlaps(body) and not body_on_perimeter

# Returns true if any part of the given body is inside the goal zone.
# If body is null, false is returned.
func overlaps(body: Node3D):
	return _overlaps_area(body, $Inside)

# Returns true if any part of the given body is inside the goal zone.
# If body is null, false is returned.
func _overlaps_area(body: Node3D, area: Area3D):
	# Check for null before using find_children (and to speed up the check).
	if body == null:
		return false
	
	# If the body's root is some physics body, it can be checked directly.
	if body is PhysicsBody3D:
		if area.overlaps_body(body):
			return true
	
	# Otherwise, inspect its descendants.
	for part in body.find_children("*", "PhysicsBody3D", true, false):
		if area.overlaps_body(part):
			return true

	return false

# When the callback returns true, the success indication will be set to Partial.
func set_partial_function(callback: Callable):
	_callback_partial = callback

# When the callback returns true, the success indication will be set to
# Complete.
func set_complete_function(callback: Callable):
	_callback_complete = callback

# Changes the appearence of the zone to inidcate different levels of success.
func set_success_indication(level: SuccessLevel):
	var floor_color = original_floor_color
	_success_level = level
	
	match level:
		SuccessLevel.COMPLETE:
			floor_color = Color(0, 1, 0)
		SuccessLevel.PARTIAL:
			floor_color = Color(1, 0, 0)
	
	$Floor.get_surface_override_material(0).albedo_color = floor_color

func get_success_level() -> SuccessLevel:
	return _success_level

# Updates the shapes that make up the goal zone to fit the given length and
# width.
func _update_size(length_m: float, width_m: float):
	area_north.shape.size.z = width_m
	area_north.position.z = -length_m/2
	area_south.shape.size.z = width_m
	area_south.position.z = length_m/2
	area_east.shape.size.z = length_m
	area_east.position.x = width_m/2
	area_west.shape.size.z = length_m
	area_west.position.x = -width_m/2
	area_inside.shape.size.x = width_m
	area_inside.shape.size.z = length_m
	floor.mesh.size.x = width_m
	floor.mesh.size.y = length_m
