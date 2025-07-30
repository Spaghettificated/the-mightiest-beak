extends Node3D

@export var mouse_sensitivity := 0.006
var rotation_x := 0.0
var rotation_y := 0.0

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotation_y -= event.relative.x * mouse_sensitivity
		rotation_x = clamp(rotation_x - event.relative.y * mouse_sensitivity, -1.2, 1.2)
		rotation_degrees = Vector3(rad_to_deg(rotation_x), rad_to_deg(rotation_y), 0)
