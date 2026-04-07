extends CharacterBody3D

@export var speed := 5.0
@export var jump_velocity := 6.0
@export var gravity := Vector3.DOWN * 9.8
@export var rotation_speed := 6.0

var input_dir: Vector3

@onready var camera: Camera3D = $CameraPivot/Camera3D
@onready var synchronizer: MultiplayerSynchronizer = $MultiplayerSynchronizer
@onready var head: CharacterBody3D = $CameraPivot/headPivot
@onready var beakArea = $CameraPivot/headPivot/beakArea
@onready var beak = $CameraPivot/headPivot/PinJoint3D

func _ready() -> void:
	if synchronizer != null:
		synchronizer.set_multiplayer_authority(str(name).to_int())
		if  synchronizer.get_multiplayer_authority() == multiplayer.get_unique_id():
			camera.make_current()

func _physics_process(delta):
	if synchronizer == null or $MultiplayerSynchronizer.get_multiplayer_authority() == multiplayer.get_unique_id() :
		apply_gravity(delta)
		get_input()
		move_and_rotate(delta)

		move_and_slide()
	
func apply_gravity(delta):
	if not is_on_floor():
		velocity += gravity * delta
	else:
		velocity.y = 0
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity

func get_input():
	input_dir = Vector3.ZERO
	var forward = -camera.global_transform.basis.z
	var right = camera.global_transform.basis.x

	if Input.is_action_pressed("↑"):
		input_dir += forward
	if Input.is_action_pressed("↓"):
		input_dir -= forward
	if Input.is_action_pressed("→"):
		input_dir += right
	if Input.is_action_pressed("←"):
		input_dir -= right
	if input_dir != Vector3.ZERO:
		input_dir = input_dir.normalized()
		
		
	if Input.is_action_pressed("dziob"):
		head.position.z = -0.8
	else:
		head.position.z = -0.4
	
	if Input.is_action_just_pressed("trzym"):
		var found = false
		for body in beakArea.get_overlapping_bodies():
			print(body)
			if body != head:
				print("found!")
				beak.node_b = body.get_path()
				found = true
				break
		if not found:
			beak.node_b = NodePath("")
	if Input.is_action_just_released("trzym"):
		beak.node_b = NodePath("")

func move_and_rotate(delta):
	var target_velocity = input_dir * speed
	velocity.x = target_velocity.x
	velocity.z = target_velocity.z
	
	#if input_dir != Vector3.ZERO:
		#var dir = -transform.basis.z.normalized()
		#var angle = dir.signed_angle_to(input_dir, Vector3.UP)
	
	var dir = -transform.basis.z.normalized()
	var camera_dir = Plane.PLANE_XZ.project(-camera.get_camera_transform().basis.z).normalized()
	var angle = dir.signed_angle_to(camera_dir, Vector3.UP)
	print("camera dir: ", camera_dir, "   dir: ", dir)
	if abs(angle)>0.01:
		#angle = min(abs(angle), rotation_speed) * sign(angle)
		angle = clamp(angle, -rotation_speed, rotation_speed)
		rotate_y(angle)
		$CameraPivot.rotate_y(-angle * 0.5)
	


func set_player_name(name):
	$name.text = name

func set_player_color(color):
	var material = StandardMaterial3D.new()
	material.albedo_color = color
	$body/MeshInstance3D.set_surface_override_material(0, material)
	$CameraPivot/headPivot/MeshInstance3D.set_surface_override_material(0, material)
	#$body/MeshInstance3D.get_active_material(0).albedo_color = color
	#$CameraPivot/headPivot/MeshInstance3D.get_active_material(0).albedo_color = color
