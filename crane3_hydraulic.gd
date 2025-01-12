extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#$Arm1.apply_torque(Vector3(0, 0, Input.get_axis("decelerate", "accelerate") * 10 * delta))
	#$Arm1.apply_torque(Vector3(Input.get_axis("accelerate", "decelerate") * 1000 * delta, 0, 0))
	$Base.apply_torque(Vector3(0, Input.get_axis("turn_right", "turn_left") * 1000 * delta, 0))
	
	# Upwards force
	$BoxSmall.apply_central_force(Vector3(0, Input.get_axis("decelerate", "accelerate") * 1000 * delta, 0))
	# Sideways force
	#$Box.apply_central_force(Vector3(Input.get_axis("turn_left", "turn_right") * 1000 * delta, 0, 0))
	"""
	var limit = $GenericJoint.get_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT)
	var new_limit = limit + Input.get_axis("decelerate", "accelerate") * 0.5 * delta
	$GenericJoint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, new_limit)
	$GenericJoint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, new_limit + 0.01)
	$Box.sleeping = false
	
	$BoxSmall.apply_central_force(Vector3(0, Input.get_axis("decelerate", "accelerate") * 1000 * delta, 0))
	"""
	
	var limit = $Node3D/HydraulicLimit.get_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT)
	var new_limit = limit + Input.get_axis("accelerate", "decelerate") * 0.1 * delta
	new_limit = clamp(new_limit, 0.05, 0.4)
	$Node3D/HydraulicLimit.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, new_limit)
	$Node3D/HydraulicLimit.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, new_limit + 0.01)
	$Node3D/HydraulicPiston.sleeping = false
	
	limit = $Node3D2/HydraulicLimit.get_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT)
	new_limit = limit + Input.get_axis("ui_up", "ui_down") * 0.3 * delta
	new_limit = clamp(new_limit, 0.05, 0.9)
	$Node3D2/HydraulicLimit.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, new_limit)
	$Node3D2/HydraulicLimit.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, new_limit + 0.01)
	$Node3D2/HydraulicPiston.sleeping = false
	print(new_limit)
