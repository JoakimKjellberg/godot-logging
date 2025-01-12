extends Node
class_name GoalZone

enum SuccessLevel {
	NONE,
	PARTIAL,
	COMPLETE,
}

var original_floor_color: Color

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	original_floor_color = $Floor.get_surface_override_material(0).albedo_color

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# Returns true if the given body is completely inside the goal zone.
func fully_contains(body: Node3D):
	var body_on_perimeter = $Perimeter.overlaps_body(body)
	return overlaps(body) and not body_on_perimeter

# Returns true if any part of the given body is inside the goal zone.
func overlaps(body: Node3D):
	return $Inside.overlaps_body(body)

# Changes the appearence of the zone to inidcate different levels of success.
func set_success_indication(level: SuccessLevel):
	var floor_color = original_floor_color
	
	match level:
		SuccessLevel.COMPLETE:
			floor_color = Color(0, 1, 0)
		SuccessLevel.PARTIAL:
			floor_color = Color(1, 0, 0)
	
	$Floor.get_surface_override_material(0).albedo_color = floor_color
