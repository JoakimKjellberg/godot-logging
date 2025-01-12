extends CharacterBody3D

const SPEED = 1.5
const ACCELERATION = 1.5
const JUMP_VELOCITY = 4.5
const ROT_SPEED_radps = deg_to_rad(90)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	#$Arm1/MeshInstance3D.rotate_y(1.5)
	#$Arm1/CollisionShape3D.rotate_y(1.5)
	
	# Turn the crane and its parts.
	rotate_y(Input.get_axis("turn_right", "turn_left") * ROT_SPEED_radps * delta)
	var angle_arm1_rad = clamp($Arm1.rotation.x + Input.get_axis("accelerate", "decelerate") * ROT_SPEED_radps * delta, 0, 1.5)
	$Arm1.rotation.x = angle_arm1_rad
	var angle_arm2_rad = clamp($Arm1/Arm2.rotation.x + Input.get_axis("ui_up", "ui_down") * ROT_SPEED_radps * delta, -2.0, 0)
	$Arm1/Arm2.rotation.x = angle_arm2_rad
	
	#push_away_rigid_bodies()
	#move_and_slide()

# Checks for collision and applies force to the rigid bodies. Call this before 'move_and_slide'.
func push_away_rigid_bodies():
	# Funny how the child-characters push objects around, while the parent does not. However, those
	# auto-generated pushes don't seem too realistic...
	for i in get_slide_collision_count():
		var coll = get_slide_collision(i)
		if coll.get_collider() is RigidBody3D:
			print("coll")
			var push_dir = -coll.get_normal()
			# How much velocity the coll needs to increase to match player velocity in the push direction
			var velocity_diff_in_push_dir = self.velocity.dot(push_dir) - coll.get_collider().linear_velocity.dot(push_dir)
			# Only count velocity towards push dir, away from character
			velocity_diff_in_push_dir = max(0., velocity_diff_in_push_dir)
			# colls with more mass than us should be harder to push. But doesn't really make sense to push faster than we are going
			const MY_APPROX_MASS_KG = 10.0
			var mass_ratio = min(1., MY_APPROX_MASS_KG / coll.get_collider().mass)
			# Optional add: Don't push coll at all if it's 4x heavier or more
			if mass_ratio < 0.25:
				continue
			# Don't push coll from above/below
			push_dir.y = 0
			# 5.0 is a magic number, adjust to your needs
			var push_force = mass_ratio * 2.0
			coll.get_collider().apply_impulse(push_dir * velocity_diff_in_push_dir * push_force, coll.get_position() - coll.get_collider().global_position)
			
			# TODO: There is a problem when turning while moving. Such a collision will not push the
			#       object.
			if velocity.length() == 0:
				pass
				print("push")
				coll.get_collider().apply_impulse(push_dir * push_force, coll.get_position() - coll.get_collider().global_position)
