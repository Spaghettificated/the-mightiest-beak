extends CharacterBody3D

var acceleration := Vector3.ZERO
var friction = 0.7

var groundness = 1.0
@export var ground_speed := 2
@export var air_speed_multiplier := 0.8
@export var sprint_speed := 4
@export var acc_time := 1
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
	speed = speed if is_on_floor() else (air_speed_multiplier * speed)
	var grav_val = 9.8
	#if left_wing:
		#grav_val -= 1.8
	#if right_wing:
		#grav_val -= 1.8
	gravity = Vector3.DOWN * grav_val
	acceleration = Vector3.ZERO
	if synchronizer == null or $MultiplayerSynchronizer.get_multiplayer_authority() == multiplayer.get_unique_id() :
		rotate_direction(delta)
		get_input()
		take_actions()
		apply_gravity(delta)
		if is_on_floor():
			ground_movement(delta)
		else:
			air_movement(delta)
		accelerate(delta)

		move_and_slide()
	
func apply_gravity(delta):
	print("wings ", left_wing, " ", right_wing)
	#velocity += gravity * delta
	#var gravL = gravity * delta / 2. 
	#var gravR = gravity * delta / 2. 
	#var gravL = gravity / 2. 
	#var gravR = gravity / 2. 
	if not is_on_floor():
		acceleration += gravity
		#var wing_up: Vector3
		#wing_up = $HeadPivot.transform.basis.y
		#wing_up = Vector3.UP
		#if left_wing:
			##wing_up = $LeftWing.transform.basis.y
			#gravL -= gravL.project(wing_up) 
			#print("wing_up ", wing_up, $LeftWing.rotation_degrees)
		#if right_wing:
			##wing_up = $RightWing.transform.basis.y
			#gravR -= gravR.project(wing_up) 
		#acceleration += gravL + gravR
	else:
		velocity.y = 0
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
			
func take_actions():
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
	if Input.is_action_just_pressed("flight→"):
		$RightWing.rotation_degrees.z = 120
	if Input.is_action_just_released("flight→"):
		$RightWing.rotation_degrees.z = 0
		$LeftWing.rotation_degrees.x = 0
		velocity.y += wing_impulse
		#velocity.z += wing_forward
	if Input.is_action_just_pressed("flight←"):
		$LeftWing.rotation_degrees.z = -120
	if Input.is_action_just_released("flight←"):
		$LeftWing.rotation_degrees.z = 0
		$LeftWing.rotation_degrees.x = 0
		velocity.y += wing_impulse
		#velocity.z += wing_forward
			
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
	
	
		
	is_sprinting = Input.is_action_pressed("sprint")
	
	
	left_wing = Input.is_action_pressed("flight←")
	right_wing = Input.is_action_pressed("flight→")
	if left_wing:
		$LeftWing.rotation.x = $CameraPivot.rotation.x
	if right_wing:
		$RightWing.rotation.x = $CameraPivot.rotation.x

func accelerate(delta):
	#var res = velocity.move_toward(target_velocity, acceleration * delta)
	#velocity.x = res.x
	#velocity.z = res.z
	#velocity.x = target_velocity.x
	#velocity.z = target_velocity.z
	velocity += acceleration * delta
	
func ground_movement(delta):
	var target_velocity = input_dir * speed
	#velocity += delta * acceleration
	var acc = speed / acc_time
	
	velocity = Plane.PLANE_XZ.project(velocity.move_toward(target_velocity, acc)) + velocity.project(Vector3.UP)
func air_movement(delta):
	var forward = -$HeadPivot.global_transform.basis.z
	var up = $HeadPivot.global_transform.basis.y
	var right = $HeadPivot.global_transform.basis.x
	if left_wing or right_wing:
		var vy = velocity.project(up).length()
		velocity = velocity.project(forward) + velocity.project(up).clampf(0, 2*vy) + velocity.project(right) * 0

func rotate_direction(delta):
	
	#if input_dir != Vector3.ZERO:
		#var dir = -transform.basis.z.normalized()
		#var angle = dir.signed_angle_to(input_dir, Vector3.UP)
	
	var dir = -transform.basis.z.normalized()
	var camera_dir = Plane.PLANE_XZ.project(-camera.get_camera_transform().basis.z).normalized()
	var angle = dir.signed_angle_to(camera_dir, Vector3.UP)
	#print("camera dir: ", camera_dir, "   dir: ", dir)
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
