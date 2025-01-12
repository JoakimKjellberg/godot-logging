extends Level

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	print("This is Level 4")

# Called every frame. 'delta_s' is the elapsed time since the previous frame.
func _process(delta_s: float) -> void:
	super(delta_s)
	# TODO: Use "level_finished.emit()" when the goal has been reached!
