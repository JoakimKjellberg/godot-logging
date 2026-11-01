@tool
extends Path3D

@export_group("Settings")
@export var prefab_scene: PackedScene:
	set(value):
		if value != prefab_scene:
			_clear_prefabs()
		prefab_scene = value
		if auto_update: _trigger_regeneration()
		
@export var spacing: float = 2.0:
	set(value):
		spacing = max(0.1, value)
		if auto_update: _trigger_regeneration()

@export_group("Prefab Rotation")
@export var prefab_rotation: Vector3 = Vector3.ZERO:
	set(value):
		prefab_rotation = value
		if auto_update: _trigger_regeneration()
		
@export var align_with_rotation: bool = false:
	set(value):
		align_with_rotation = value
		if auto_update: _trigger_regeneration()
		
@export var align_with_path_direction: bool = true:
	set(value):
		align_with_path_direction = value
		if auto_update: _trigger_regeneration()

@export_group("Prefab Scaling")
@export var prefab_scaling: Vector3 = Vector3(1,1,1):
	set(value):
		prefab_scaling = value
		if auto_update: _trigger_regeneration()
		
## Uses the "x" value of Prefab Scaling
@export var sync_scaling: bool = false:
	set(value):
		sync_scaling = value
		if auto_update: _trigger_regeneration()
		
@export var uniform_scaling: bool = true:
	set(value):
		uniform_scaling = value
		if auto_update: _trigger_regeneration()
		
@export_group("Unique Object Id")
@export var use_unique_object_ids: bool = false:
	set(value):
		use_unique_object_ids = value
		if auto_update: _trigger_regeneration() 
		
@export var unique_id_starting_value: int = 100:
	set(value):
		unique_id_starting_value = value
		if auto_update: _trigger_regeneration()
		
@export_group("Controls")
@export var auto_update: bool = true:
	set(value):
		auto_update = value
		if auto_update: _trigger_regeneration()

var _prefab_instances: Array[Node3D] = []

var _initialised: bool = false

func _ready() -> void:
	_rebuild_instance_list()

func _enter_tree() -> void:
	_initialise()
	
func _process(delta: float) -> void:
	if not Engine.is_editor_hint():
		return
	
	if not _initialised:
		_initialise()
	
func _initialise():
	if _initialised:
		return
	
	if not curve:
		return
	
	if not curve.changed.is_connected(_on_curve_changed):
		curve.changed.connect(_on_curve_changed)
		
	_initialised = true
	
	if prefab_scene and auto_update:
		_trigger_regeneration()

func _rebuild_instance_list():
	_prefab_instances.clear()
	
	if not prefab_scene:
		return
		
	var prefab_name = prefab_scene.resource_path.get_file().get_basename()
	
	for child in get_children():
		if child is Node3D and child.name.begins_with(prefab_name + "_"):
			_prefab_instances.append(child)

func _on_curve_changed():
	if auto_update:
		_trigger_regeneration()
		
func _trigger_regeneration():
	call_deferred("_update_prefabs")

func _update_prefabs():
	if not is_instance_valid(self):
		return
	if not prefab_scene:
		return
	
	if not curve:
		return
	
	var path_length = curve.get_baked_length()
	if path_length <= 0:
		_clear_prefabs()
		return
	
	# Calculate how many instances we need
	var needed_count = 0
	var distance = 0.0
	while distance < path_length:
		needed_count += 1
		distance += spacing
	
	# Add new instances if we need more
	while _prefab_instances.size() < needed_count:
		var new_instance = prefab_scene.instantiate()
		
		if use_unique_object_ids:
			if "ObjId" in new_instance:
				var objId = unique_id_starting_value + _prefab_instances.size()
				new_instance.ObjId = objId
			
		var prefab_name = prefab_scene.resource_path.get_file().get_basename()
		new_instance.name = "%s_%d" % [prefab_name, _prefab_instances.size()]
		add_child(new_instance)
		
		if Engine.is_editor_hint():
			new_instance.owner = get_tree().edited_scene_root
		
		_prefab_instances.append(new_instance)
	
	# Remove excess instances if we have too many
	while _prefab_instances.size() > needed_count:
		var instance = _prefab_instances.pop_back()
		instance.queue_free()
	
	var rotation_basis: Basis
	if align_with_rotation:
		rotation_basis = Basis.from_euler(prefab_rotation)
	
	# Update positions and rotations of all instances
	distance = 0.0
	var index = 0
	while distance < path_length and index < _prefab_instances.size():
		var instance = _prefab_instances[index]
		
		var object_transform: Transform3D
		if align_with_path_direction or align_with_rotation:
			object_transform = curve.sample_baked_with_rotation(distance, false, true)
		else:
			object_transform = Transform3D.IDENTITY
			object_transform.origin = curve.sample_baked(distance)
		
		# Apply custom rotation if align_with_rotation is enabled
		if align_with_rotation:
			object_transform.basis = object_transform.basis * rotation_basis
			
		var scale_to_apply: Vector3
		if sync_scaling:
			if uniform_scaling:
				var uniform_scale = prefab_scaling.x
				scale_to_apply = Vector3(uniform_scale, uniform_scale, uniform_scale)
			else:
				scale_to_apply = prefab_scaling
		else:
			scale_to_apply = Vector3(1,1,1)
		
		object_transform.basis = object_transform.basis.scaled(scale_to_apply)
			
		
		instance.transform = object_transform
		
		distance += spacing
		index += 1
		
func _clear_prefabs():
	for instance in _prefab_instances:
		if is_instance_valid(instance):
			instance.queue_free()
	_prefab_instances.clear()

func _get_property_list() -> Array[Dictionary]:
	return []
