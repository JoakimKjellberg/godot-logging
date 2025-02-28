extends Node3D

var level_resources_path = "res://levels/"
var level_resources = ["terrain", "level_1", "level_2", "level_3", "level_4"]
var level_index: int = -1
var level: Level = null

var camera_angle_offset = Vector3()
@onready var camera_distance_m = $CameraPivot/SpringArm3D.spring_length
var time_since_camera_adjusment_s = 0.0

@onready var hud = $HUD

const ZOOM_STEP_m = 1.0
const ZOOM_SPEED_mps = 5.0
const ZOOM_MIN_m = 4.0
const ZOOM_MAX_m = 12.0
const CAMERA_RESET_TIME_s = 2.0
const MOUSE_SENSITIVITY = 0.003

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Load the next (first) level only when there is idle time. Seems to be
	# required in the _ready() function...
	call_deferred("load_next_level")
	print("Main scene loaded")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	if Input.is_action_just_pressed("change_level"):
		load_next_level()
	
	var player_node = level.get_controlled_node() # null if the player is not in control.
	var player_vehicle = level.get_vehicle() # null if the player_node is not a vehicle.
	
	# Make the camera follow the vehicle/object.
	if player_node:
		# TODO: Decide if this should be used globally or not. Is currently also
		#       set in "character.gd". It hides the mouse pointer.
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		
		# Make sure the camera pitch follows the vehicle only in the vehicle's
		# Z direction. This will however cause the camera's horizontal rotation
		# to be aligned with the vehicle's plane, not the world's horizontal
		# plane.
		var camera_pitch_factor = player_node.transform.basis.z.dot($CameraPivot.transform.basis.z)
		
		$CameraPivot.global_position = player_node.global_position
		$CameraPivot.rotation.x = lerp_angle($CameraPivot.rotation.x, camera_pitch_factor * player_node.rotation.x + camera_angle_offset.x, 3 * delta_s)
		$CameraPivot.rotation.y = lerp_angle($CameraPivot.rotation.y, player_node.rotation.y + deg_to_rad(180) + camera_angle_offset.y, 3 * delta_s)
		
		# Reset the camera view after some time.
		time_since_camera_adjusment_s += delta_s
		if player_vehicle and time_since_camera_adjusment_s >= CAMERA_RESET_TIME_s:
			if player_vehicle.get_velocity_mps() > 5 / 3.6:
				camera_angle_offset.y = 0
			elif player_vehicle.get_velocity_mps() < -5 / 3.6:
				camera_angle_offset.y = deg_to_rad(180)
		
		# Allow for camera zoom.
		var zoom_input = int(Input.is_action_just_pressed("camera_zoom_out")) - int(Input.is_action_just_pressed("camera_zoom_in"))
		camera_distance_m += zoom_input * ZOOM_STEP_m
		camera_distance_m = clamp(camera_distance_m, ZOOM_MIN_m, ZOOM_MAX_m)
		$CameraPivot/SpringArm3D.spring_length = move_toward($CameraPivot/SpringArm3D.spring_length, camera_distance_m, ZOOM_SPEED_mps * delta_s)
		
	if player_vehicle:
		hud.set_speed(player_vehicle.get_velocity_mps())
		hud.set_gear(player_vehicle.get_active_gear())
		hud.set_parking_brake(player_vehicle.get_parking_brake_applied())

func _unhandled_input(event: InputEvent) -> void:
	if not level:
		# A level has not yet been loaded, so there is no use checking events.
		return
	
	# Using this function for checking mouse movement allows for fetching the
	# relative movement.
	# TODO: Modify getting of the input to allow for remapping of keys.
	if event is InputEventMouseMotion:
		camera_angle_offset.x -= event.relative.y * MOUSE_SENSITIVITY
		camera_angle_offset.y -= event.relative.x * MOUSE_SENSITIVITY
		# Prevent the camera from rotating too far up or down.
		camera_angle_offset.x = clampf(camera_angle_offset.x, deg_to_rad(-90), deg_to_rad(90))
		# Wrap the horizontal angle to avoid wind-up.
		camera_angle_offset.y = wrap(camera_angle_offset.y, -PI, PI)
		
		time_since_camera_adjusment_s = 0
	
	# TODO: Consider adding camera control for cranes as well.
	if level.get_controlled_node() is Crane:
		camera_angle_offset = Vector3(-0.5, PI/4, 0)

func _on_level_finished():
	print("Level finished!")
	# Cannot unload the level while it's still emitting the signal. Need to do
	# it after this callback is done.
	call_deferred("load_next_level")

# Unloads the current level and loads the next one.
func load_next_level() -> void:
	# Choose next.
	level_index = wrapi(level_index + 1, 0, len(level_resources))
	hud.set_level_number(level_index + 1)
	
	# Make mouse pointer visible, since some levels/vehicles may hide it.
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	# Unload
	if level != null:
		# It seems the connected signals do not need to be disconnected.
		# Possibly because the level is freed.
		level.free()
	
	# Load
	var path = level_resources_path + level_resources[level_index] + ".tscn"
	level = load(path).instantiate()
	get_tree().root.add_child(level)
	
	# Attach to various items in the level.
	level.level_finished.connect(_on_level_finished)
	
	# Move the camera follow the vehicle.
	if level.get_controlled_node():
		#$CameraPivot.global_position = level.get_controlled_node().global_position
		camera_angle_offset = Vector3(deg_to_rad(-25), 0, 0)
		
		# Make sure the camera does not get stuck underneath the vehicle-related
		# objects.
		# First, clear the ones from the previous level.
		$CameraPivot/SpringArm3D.clear_excluded_objects()
		for node in level.get_all_controllable_nodes():
			$CameraPivot/SpringArm3D.add_excluded_object(node)
	else:
		print("No vehicle found! Cannot move camera.")
