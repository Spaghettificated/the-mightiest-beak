extends CharacterBody3D

var groundness = 1
@export var ground_speed := 2
@export var air_speed_multiplier := 0.8
@export var sprint_speed := 4
var is_sprinting = false
var speed = ground_speed
var right_wing = false
var left_wing = false
@export var jump_velocity := 2.5
@export var wing_impulse := 1.5
@export var wing_forward := 0.5
#@export var mass := 1.0
@export var gravity := Vector3.DOWN * 9.8
@export var rotation_speed := 6.0

var input_dir: Vector3

@onready var camera: Camera3D = $CameraPivot/Camera3D
@onready var synchronizer: MultiplayerSynchronizer = $MultiplayerSynchronizer
@onready var head_pivot: Node3D = $HeadPivot
@onready var head: CharacterBody3D = $HeadPivot/Head
@onready var beakArea = $HeadPivot/Head/beakArea
@onready var beak = $HeadPivot/Head/PinJoint3D
#@onready var camera = get_child(2)

func _ready() -> void:
	if synchronizer != null:
		synchronizer.set_multiplayer_authority(str(name).to_int())
		if  synchronizer.get_multiplayer_authority() == multiplayer.get_unique_id():
			camera.make_current()

func _physics_process(delta):
	speed = sprint_speed if is_sprinting else ground_speed
	speed = speed if is_on_floor() else air_speed_multiplier * speed
	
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
		head.position = $HeadPivot/HeadExtendedPos.position
	else:
		head.position = $HeadPivot/HeadRetractedPos.position
	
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
		
	is_sprinting = Input.is_action_pressed("sprint")
	
	if Input.is_action_just_pressed("flight→"):
		$RightWing.rotation_degrees.z = 120
	if Input.is_action_just_released("flight→"):
		$RightWing.rotation_degrees.z = 0
		velocity.y += wing_impulse
		velocity.z += wing_forward
	if Input.is_action_just_pressed("flight←"):
		$LeftWing.rotation_degrees.z = -120
	if Input.is_action_just_released("flight←"):
		$LeftWing.rotation_degrees.z = 0
		velocity.y += wing_impulse
		velocity.z += wing_forward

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
	#if abs(angle)>0.01:
		#angle = min(abs(angle), rotation_speed) * sign(angle)
	angle = clamp(angle, -rotation_speed, rotation_speed)
	rotate_y(angle)
	$CameraPivot.rotate_y(-angle)
	head_pivot.rotation.x = $CameraPivot.rotation.x
	


func set_player_name(name):
	$name.text = name

func set_player_color(color):
	#var material = StandardMaterial3D.new()
	#material.albedo_color = color
	#$body/MeshInstance3D.set_surface_override_material(0, material)
	#$CameraPivot/headPivot/MeshInstance3D.set_surface_override_material(0, material)
	$name.outline_modulate = color
	#$body/MeshInstance3D.get_active_material(0).albedo_color = color
	#$CameraPivot/headPivot/MeshInstance3D.get_active_material(0).albedo_color = color
