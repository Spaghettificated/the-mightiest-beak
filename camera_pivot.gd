extends Node3D

@export var mouse_sensitivity := 0.006
var rotation_x := 0.0
var rotation_y := 0.0

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotation.y -= event.relative.x * mouse_sensitivity
		rotation.x = clamp(rotation.x - event.relative.y * mouse_sensitivity, -1.2, 1.2)
