extends Node3D

var mouse_visible: bool = false

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	$spawner.spawn_all()
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("exit"):
		var mode = Input.MOUSE_MODE_VISIBLE if mouse_visible else Input.MOUSE_MODE_CAPTURED
		Input.set_mouse_mode(mode)
		mouse_visible = not mouse_visible
