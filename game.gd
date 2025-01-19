extends Node3D

var level_resources_path = "res://levels/"
var level_resources = ["terrain", "level_1", "level_2", "level_3", "level_4"]
var level_index: int = -1
var level: Level = null

@onready var hud = $HUD

const ZOOM_STEP_m = 1.0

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
	
	# Make the camera follow the vehicle.
	if level.get_vehicle():
		var camera_goal: Node3D = level.get_vehicle().get_node("CameraPosition")
		$Camera.position = $Camera.position.lerp(camera_goal.global_transform.origin, 3 * delta_s)
		if level.get_vehicle().has_node("CameraTarget"):
			$Camera.look_at(level.get_vehicle().get_node("CameraTarget").global_position, Vector3(0, 1, 0))
		else:
			$Camera.look_at(level.get_vehicle().position, Vector3(0, 1, 0))
	
		var zoom_factor = int(Input.is_action_just_pressed("camera_zoom_in")) - int(Input.is_action_just_pressed("camera_zoom_out"))
		camera_goal.transform.origin += zoom_factor * Vector3(0, -ZOOM_STEP_m * 0.3, ZOOM_STEP_m)
		
		if level.get_vehicle() is Vehicle:
			hud.setSpeed((level.get_vehicle() as Vehicle).linear_velocity.length())

func _on_level_finished():
	print("Level finished!")
	# Cannot unload the level while it's still emitting the signal. Need to do
	# it after this callback is done.
	call_deferred("load_next_level")

# Unloads the current level and loads the next one.
func load_next_level() -> void:
	# Choose next.
	level_index = wrapi(level_index + 1, 0, len(level_resources))
	hud.setLevelNumber(level_index + 1)
	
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
	if level.get_vehicle():
		var cameraPos: Node3D = level.get_vehicle().get_node("CameraPosition")
		$Camera.transform = cameraPos.global_transform
	else:
		print("No vehicle found! Cannot move camera.")
