extends CharacterBody3D


const MAX_SPEED = 2.0
const ACC = 0.5
var speed = Vector3.ZERO
#const JUMP_VELOCITY = 4.5


func _physics_process(delta: float) -> void:
	# Add the gravity.
	#if not is_on_floor():
	#	velocity += get_gravity() * delta

	# Handle jump.
	#if Input.is_action_just_pressed("ui_accept") and is_on_floor():
	#	velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("turn_left", "turn_right", "accelerate", "decelerate")
	var input_height = Input.get_axis("ui_down", "ui_up")
	var direction := (transform.basis * Vector3(input_dir.x, input_height, input_dir.y)).normalized()
	
	#speed = clamp(speed + ACC * delta, 0, MAX_SPEED)
	speed.x = move_toward(speed.x, input_dir.x * MAX_SPEED, ACC * delta)
	speed.y = move_toward(speed.y, input_height * MAX_SPEED, ACC * delta)
	speed.z = move_toward(speed.z, input_dir.y * MAX_SPEED, ACC * delta)
	print(speed)
	velocity = speed
	
	"""if direction:
		velocity = direction * speed
	else:
		#speed = move_toward(speed, 0, ACC * delta)
		velocity = Vector3.ZERO"""

	move_and_slide()
