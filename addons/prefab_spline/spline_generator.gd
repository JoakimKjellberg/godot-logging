@tool
extends EditorPlugin

var toolbar_button: Button
var placer_script = preload("res://addons/prefab_spline/prefab_spline_placer.gd")

func _enter_tree() -> void:
	toolbar_button = Button.new()
	toolbar_button.text = "Place PrefabSpline"
	toolbar_button.flat = false
	toolbar_button.tooltip_text = "Generate Prefab Path"
	toolbar_button.pressed.connect(_on_toolbar_button_pressed)
	
	add_control_to_container(CONTAINER_SPATIAL_EDITOR_MENU, toolbar_button)

func _exit_tree() -> void:
	remove_control_from_container(CONTAINER_SPATIAL_EDITOR_MENU, toolbar_button)
	if is_instance_valid(toolbar_button):
		toolbar_button.free()
	
func _on_toolbar_button_pressed():
	var editor_interface = get_editor_interface()
	var edited_scene = editor_interface.get_edited_scene_root()
	if not edited_scene:
		printerr("No scene currently being edited.")
		return
		
	var base_name = "PrefabPath"
	var new_name = base_name
	var counter = 0 
		
	while edited_scene.has_node(new_name):
		counter += 1
		new_name = "%s_%d" % [base_name, counter]
		
	var path_node = Path3D.new()
	path_node.name = new_name
	
	path_node.curve = Curve3D.new()
	path_node.curve.add_point(Vector3(0, 0, 0))
	path_node.curve.add_point(Vector3(0, 0, 10))
	
	path_node.set_script(placer_script)
	path_node.set("auto_update", true)
	path_node.set("prefab_scene", null)
	
	edited_scene.add_child(path_node)
	path_node.owner = edited_scene

	
	print("Successfully generated PrefabPath Node.")
