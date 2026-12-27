extends Node3D

var level_resources_path = "res://levels/"
var level_resources = [
	"level_car_1",
	"level_car_2",
	"level_car_3",
	"level_car_4",
	"level_semi_1",
	"level_semi_2",
	"level_semi_3",
	"terrain",
	"level_1",
	"level_2",
	"level_3",
	"level_4",
	"terrain_2",
]
var level_index: int = -1
var level: Level = null
var play_finish_animation = false
# When the level has finished, this is true if all its goals were completed.
var level_success = false

var camera_angle_offset = Vector3()
@onready var camera_pivot = $CameraPivot
@onready var camera_arm = $CameraPivot/SpringArm3D
@onready var camera_distance_m = camera_arm.spring_length
@onready var camera_distance_default_m = camera_distance_m
var time_since_finish_animation_start_s = 0.0
var freelookActive = false

@onready var hud = $HUD

const ZOOM_STEP_m = 1.0
const ZOOM_SPEED_mps = 5.0
const ZOOM_MIN_m = 4.0
const ZOOM_MAX_m = 20.0
const CAMERA_RESET_TIME_s = 2.0
const CAMERA_FINISH_ANIMATION_DISTANCE_m = 20.0
const CAMERA_FINISH_ANIMATION_ANGLE_X_rad = deg_to_rad(-50)
const CAMERA_FINISH_ANIMATION_ANGLE_Y_rad = deg_to_rad(30)
const FINISH_ANIMATION_TIME_s = 4.0
const MOUSE_SENSITIVITY = 0.003

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Load the next (first) level only when there is idle time. Seems to be
	# required in the _ready() function...
	call_deferred("load_next_level")
	print("Main scene loaded")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	if level == null:
		return
	
	if Input.is_action_just_pressed("change_level"):
		play_finish_animation = false # Make sure this is reset, in case it was set.
		load_next_level()
	elif Input.is_action_just_pressed("restart"):
		play_finish_animation = false # Make sure this is reset, in case it was set.
		reload_level()
	
	var player_node = level.get_active_node() # null if there is no active node.
	var player_vehicle = level.get_active_vehicle() # null if the active node is not a vehicle.
	
	if play_finish_animation:
		camera_pivot.rotation.x = lerp_angle(camera_pivot.rotation.x, CAMERA_FINISH_ANIMATION_ANGLE_X_rad, 1 * delta_s)
		camera_pivot.rotation.y = lerp_angle(camera_pivot.rotation.y, player_node.rotation.y + CAMERA_FINISH_ANIMATION_ANGLE_Y_rad, 1 * delta_s)
		camera_arm.spring_length = move_toward(camera_arm.spring_length, CAMERA_FINISH_ANIMATION_DISTANCE_m, 5 * delta_s)
		
		# Check if animation has finished.
		time_since_finish_animation_start_s += delta_s
		if time_since_finish_animation_start_s >= FINISH_ANIMATION_TIME_s:
			play_finish_animation = false
			if level_success:
				load_next_level()
			else:
				reload_level()
	# Make the camera follow the vehicle/object.
	elif player_node:
		# TODO: Decide if this should be used globally or not. Is currently also
		#       set in "crane.gd" and "crane_rigid.gd". It hides the mouse pointer.
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		
		if hud.is_level_info_visible():
			if Input.is_action_just_pressed("hand_brake"):
				hud.hide_level_info()
		elif Input.is_action_just_pressed("change_vehicle"):
			level.enable_controls_for_active_node(false)
			level.switch_active_node()
			level.enable_controls_for_active_node(true)
		else:
			level.enable_controls_for_active_node(true)
		
		# Make sure the camera pitch follows the vehicle only in the vehicle's
		# Z direction. This will however cause the camera's horizontal rotation
		# to be aligned with the vehicle's plane, not the world's horizontal
		# plane.
		var camera_pitch_factor = player_node.transform.basis.z.dot(camera_pivot.transform.basis.z)
		
		# The camera shall only be rotated together with the node if it is a vehicle.
		var node_rotation = player_node.rotation
		if level.get_active_node() and not level.get_active_vehicle():
			node_rotation = Vector3()
		
		# Make the camera follow the object.
		# Moving the pivot point up a bit solves the issue with the spring arm bveing affected by
		# cones on the ground.
		var pivot_pos = player_node.global_position + 0.5*Vector3.UP
		if player_node.has_method("has_camera_pivot") and \
				player_node.has_camera_pivot() and \
				player_node.has_method("get_camera_pivot"):
			pivot_pos = player_node.get_camera_pivot()
		camera_pivot.global_position = pivot_pos
		
		# Smoothly rotate the camera when the object is rotated.
		camera_pivot.rotation.x = lerp_angle(camera_pivot.rotation.x, camera_pitch_factor * node_rotation.x + camera_angle_offset.x, 3 * delta_s)
		camera_pivot.rotation.y = lerp_angle(camera_pivot.rotation.y, node_rotation.y + deg_to_rad(180) + camera_angle_offset.y, 3 * delta_s)
		
		# Toggle camera mode.
		if Input.is_action_just_pressed("toggle_camera_mode"):
			freelookActive = false
		
		if player_vehicle and freelookActive:
			hud.set_camera_mode(hud.camera_mode.FREELOOK)
		elif player_vehicle:
			hud.set_camera_mode(hud.camera_mode.DEFAULT)
		else:
			hud.set_camera_mode(hud.camera_mode.MANUAL)
		
		# Reset the camera view when freelook is inactive, but only in vehicles.
		if player_vehicle and not freelookActive:
			if player_vehicle.get_velocity_mps() > 1 / 3.6:
				camera_angle_offset.y = 0
			elif player_vehicle.get_velocity_mps() < -1 / 3.6:
				camera_angle_offset.y = deg_to_rad(180)
		
		# Allow for camera zoom.
		var zoom_input = int(Input.is_action_just_pressed("camera_zoom_out")) - int(Input.is_action_just_pressed("camera_zoom_in"))
		camera_distance_m += zoom_input * ZOOM_STEP_m
		camera_distance_m = clamp(camera_distance_m, ZOOM_MIN_m, ZOOM_MAX_m)
		camera_arm.spring_length = move_toward(camera_arm.spring_length, camera_distance_m, ZOOM_SPEED_mps * delta_s)
		
		if player_vehicle:
			hud.set_speed(player_vehicle.get_velocity_mps())
			hud.set_gear(player_vehicle.get_active_gear())
			hud.set_parking_brake(player_vehicle.get_parking_brake_applied())

func _unhandled_input(event: InputEvent) -> void:
	if not level or hud.is_level_info_visible():
		# A level has not yet been loaded (or not started), so there is no use checking events.
		return
	
	var camera_control_enabled = level.get_active_vehicle() or \
		(level.get_active_node() and Input.is_action_pressed("camera_free_look"))
	
	# Using this function for checking mouse movement allows for fetching the
	# relative movement.
	# TODO: Modify getting of the input to allow for remapping of keys.
	if camera_control_enabled and event is InputEventMouseMotion:
		camera_angle_offset.x -= event.relative.y * MOUSE_SENSITIVITY
		camera_angle_offset.y -= event.relative.x * MOUSE_SENSITIVITY
		# Prevent the camera from rotating too far up or down.
		camera_angle_offset.x = clampf(camera_angle_offset.x, deg_to_rad(-90), deg_to_rad(90))
		# Wrap the horizontal angle to avoid wind-up.
		camera_angle_offset.y = wrap(camera_angle_offset.y, -PI, PI)
	
		# Manually controlling the camera is enough to activate freelook.
		freelookActive = true

func _on_level_finished():
	print("Level finished!")
	play_finish_animation = true
	time_since_finish_animation_start_s = 0
	level_success = true

func _on_level_failed():
	print("Level failed!")
	play_finish_animation = true
	time_since_finish_animation_start_s = 0
	level_success = false

# Unloads the current level and loads it again.
func reload_level() -> void:
	level_index -= 1
	load_next_level()

# Unloads the current level and loads the next one.
func load_next_level() -> void:
	# Choose next.
	level_index = wrapi(level_index + 1, 0, len(level_resources))
	
	# Make mouse pointer visible, since some levels/vehicles may hide it.
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	# Unload
	if level != null:
		# It seems the connected signals do not need to be disconnected.
		# Possibly because the level is freed.
		level.free()
	
	# Load
	var path = level_resources_path + level_resources[level_index] + ".tscn"
	print(path)
	level = load(path).instantiate()
	get_tree().root.add_child(level)
	hud.show_level_info(level.name(), level.description())
	
	# Attach to various items in the level.
	level.level_finished.connect(_on_level_finished)
	level.level_failed.connect(_on_level_failed)
	
	# Set camera properties to their default values.
	camera_angle_offset = Vector3(deg_to_rad(-25), 0, 0)
	camera_arm.spring_length = camera_distance_default_m
	camera_distance_m = camera_distance_default_m
	freelookActive = false
	hud.set_camera_mode(hud.camera_mode.DEFAULT)
	
	# Make sure the camera does not get stuck underneath the vehicle-related
	# objects.
	# First, clear the ones from the previous level.
	camera_arm.clear_excluded_objects()
	for node in level.get_all_camera_ignored_nodes():
		camera_arm.add_excluded_object(node)
