"""
Assign this script to a VehicleBody3D inside a Trailer class (Node3D).
"""
extends VehicleBody3D

@onready var trailer: Trailer = get_parent()

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if is_instance_valid(trailer):
		trailer.integrate_forces(state)
