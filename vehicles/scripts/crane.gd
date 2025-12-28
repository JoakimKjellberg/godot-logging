class_name Crane extends CharacterBody3D

const ROT_SPEED_radps = deg_to_rad(40)
const ROT_SPEED_ARM2_radps = ROT_SPEED_radps * 1.2
const ROT_ACCELERATION_radps2 = deg_to_rad(90)
const ROT_ACCELERATION_ARM2_radps2 = ROT_ACCELERATION_radps2 * 2
const LIN_SPEED_ARM3_mps = 0.3
const LIN_ACCELERATION_ARM3_mps2 = 1.0
var rot_velocities_radps = Vector3.ZERO # Just holds 3 velocities. Not a real vector.
var length_velocity_mps = 0.0
var player_in_control = false

var last_safe_angles_rad = Vector3.ZERO # Just holds 3 angles. Not a real vector.
var last_safe_length_m = 0.0
var restore_last_safe_values = false
var last_highlighted_body: RigidBody3D

var xray_material = preload("res://materials/inverted_hull_outline_xray.tres")

func _ready() -> void:
	$Arm1/Area3D.body_entered.connect(on_protection_zone_entered)
	$Arm1/Arm2/Area3D.body_entered.connect(on_protection_zone_entered)
	$Arm1/Arm2/Arm3/Area3D.body_entered.connect(on_protection_zone_entered)

func _physics_process(delta: float) -> void:
	if restore_last_safe_values:
		rotation.y = last_safe_angles_rad.x
		$Arm1.rotation.x = last_safe_angles_rad.y
		$Arm1/Arm2.rotation.x = last_safe_angles_rad.z
		$Arm1/Arm2/Arm3.position.z = last_safe_length_m
		rot_velocities_radps = Vector3.ZERO
		length_velocity_mps = 0
		restore_last_safe_values = false
		print("values restored")
		return
	else:
		last_safe_angles_rad.x = rotation.y
		last_safe_angles_rad.y = $Arm1.rotation.x
		last_safe_angles_rad.z = $Arm1/Arm2.rotation.x
		last_safe_length_m = $Arm1/Arm2/Arm3.position.z
	
	var input = Vector3.ZERO
	var input_length = 0.0
	var input_toggle_attach = false
	if player_in_control and not Input.is_action_pressed("camera_free_look"):
		input.x = clamp(-Input.get_last_mouse_velocity().x * 0.005, -1, 1)
		input.y = clamp(Input.get_last_mouse_velocity().y * 0.005, -1, 1)
		input.z = Input.get_axis("accelerate", "decelerate")
		input_length = Input.get_axis("turn_right", "turn_left")
		input_toggle_attach = Input.is_action_just_pressed("toggle_connection")
	
	rot_velocities_radps.x = move_toward(rot_velocities_radps.x, input.x * ROT_SPEED_radps, ROT_ACCELERATION_radps2 * delta) # Rotation.
	rot_velocities_radps.y = move_toward(rot_velocities_radps.y, input.y * ROT_SPEED_radps, ROT_ACCELERATION_radps2 * delta) # Arm 1.
	rot_velocities_radps.z = move_toward(rot_velocities_radps.z, input.z * ROT_SPEED_ARM2_radps * 2, ROT_ACCELERATION_ARM2_radps2 * delta) # Arm 2.
	length_velocity_mps = move_toward(length_velocity_mps, input_length * LIN_SPEED_ARM3_mps * 2, LIN_ACCELERATION_ARM3_mps2 * delta) # Arm 3.
	
	# Move the arms.
	rotation.y = rotation.y + rot_velocities_radps.x * delta
	$Arm1.rotation.x = clamp($Arm1.rotation.x + rot_velocities_radps.y * delta, deg_to_rad(5), deg_to_rad(110))
	$Arm1/Arm2.rotation.x = clamp($Arm1/Arm2.rotation.x + rot_velocities_radps.z * delta, deg_to_rad(-120), deg_to_rad(-5))
	$Arm1/Arm2/Arm3.position.z = clamp($Arm1/Arm2/Arm3.position.z + length_velocity_mps * delta, -0.7, 0)
	
	# Update the hook to point straight down.
	$Arm1/Arm2/Arm3/Hook.global_rotation.x = 0
	
	# Handle attach/detach of the carried object.
	var object = $Arm1/Arm2/Arm3/Hook/RayCast3D.get_collider()
	var body: RigidBody3D
	if object is RigidBody3D and object is not Vehicle:
		body = object as RigidBody3D
	
	if input_toggle_attach and $Arm1/Arm2/Arm3/PinJoint3D.get_node_b():
		$Arm1/Arm2/Arm3/PinJoint3D.set_node_b("")
	elif input_toggle_attach and object:
		$Arm1/Arm2/Arm3/PinJoint3D.set_node_b(object.get_path())
	
	# Color the object which the crane hovers above.
	if body and not $Arm1/Arm2/Arm3/PinJoint3D.get_node_b():
		restore_highlight_body()
		highlight_body(body, [Color(.5, .5, 0)])
	else:
		# When carrying an object, restore its colors.
		restore_highlight_body()

# If in_control is true, the player can control the crane.
# TODO: Move this to some base class or similar... Interface??
func set_in_control(in_control: bool):
	player_in_control = in_control
	
	if in_control:
		# Set to Captured in order to fetch the speed of the mouse, even if it would
		# have hit the side of the screen. This also hides the mouse pointer.
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func on_protection_zone_entered(body: Node3D):
	if body is StaticBody3D or body is Vehicle:
		print("static or vehicle!")
		restore_last_safe_values = true

# Sets the material overlay of all the body's meshes to highlight it.
func highlight_body(body: RigidBody3D, _colors: Array[Color]):
	last_highlighted_body = body
	for mesh in body.find_children("*", "MeshInstance3D"):
		mesh.material_overlay = xray_material

# Removes the material overlay of the last body that was highlighted with 'highlight_body'.
func restore_highlight_body():
	if not last_highlighted_body:
		return
	
	for mesh in last_highlighted_body.find_children("*", "MeshInstance3D"):
		mesh.material_overlay = null
	
	last_highlighted_body = null
