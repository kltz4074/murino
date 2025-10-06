extends CharacterBody3D

# object references :3)
@onready var head: Node3D = $Head # head reference 0-0
@onready var standing_collision_shape: CollisionShape3D = $Standing_collision_shape # standing collision shape
@onready var crouching_collision_shape: CollisionShape3D = $crouching_collision_shape # crouching collision shape
@onready var ray_cast_3d: RayCast3D = $RayCast3D # 3D raycast to check is something under the player

@export_category("movement settings")
@export var walking_speed = 5.0
@export var sprinting_speed = 8.0
@export var crouching_speed = 3.0
@export var current_speed = 5.0
@export var mouse_sens = 0.1
@export var joystick_sens = 5.0 
@export var jump_velocity = 4.5

@export_category("activation/deactivation")
@export var CanWalk = true
@export var CanRun = true
@export var CanCrouch = true
@export var CanJump = true

@export_category("etc..")
@export var lerp_speed = 10.0
@export var crouching_deph = -0.5

@export var WalkAnimSpeed: float = 10.0
@export var WalkAnimHeigh: Vector3 = Vector3(0, 0.7, 0)
var StarterHeadPos: Vector3

var direction = Vector3.ZERO

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	StarterHeadPos = head.position
	
func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x * mouse_sens))
		head.rotate_x(deg_to_rad(-event.relative.y * mouse_sens))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-90), deg_to_rad(90))
	if event is InputEventMouseButton:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
func _physics_process(delta: float) -> void:
	
	if Input.is_action_pressed("ExitToMainMenu"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if Input.is_action_pressed("joyWalk") and Input.is_action_pressed("joyLeft"):
		current_speed = sprinting_speed
	else:
		current_speed = walking_speed
	
	var joystick_input_x = Input.get_axis("look_left", "look_right")
	var joystick_input_y = Input.get_axis("look_down", "look_up") 

	if joystick_input_x != 0:
		rotate_y(deg_to_rad(-joystick_input_x * joystick_sens))

	if joystick_input_y != 0:
		head.rotate_x(deg_to_rad(joystick_input_y * joystick_sens))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-90), deg_to_rad(90))

	if Input.is_action_pressed("crouch"):
		if CanCrouch and is_on_floor():
			current_speed = crouching_speed
			head.position.y = lerp(head.position.y, 0.7 + crouching_deph, delta * lerp_speed)
			standing_collision_shape.disabled = true
			crouching_collision_shape.disabled = false
	elif !ray_cast_3d.is_colliding():
		if CanCrouch:
			standing_collision_shape.disabled = false
			crouching_collision_shape.disabled = true
			head.position.y = lerp(head.position.y, 0.7, delta * lerp_speed)
		if Input.is_action_pressed("sprint") and CanWalk and CanRun or Input.is_action_pressed("forward") and Input.is_action_pressed("sprint") and CanWalk and CanRun or Input.is_action_pressed("joyLeft") and  Input.is_action_pressed("joyWalk") and CanWalk and CanRun:
			 # sprint
			current_speed = sprinting_speed
		else:
			current_speed = walking_speed
			
			
	
	
	
	# Add the gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump
	if Input.is_action_just_pressed("jump") and is_on_floor() and CanJump:
		velocity.y = jump_velocity

	if CanWalk:
		# Get the input direction and handle the movement/deceleration
		var input_dir := Input.get_vector("left", "right", "forward", "backward")
		direction = lerp(direction, (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), delta * lerp_speed)

		if direction:
			velocity.x = direction.x * current_speed
			velocity.z = direction.z * current_speed
		else:
			velocity.x = move_toward(velocity.x, 0, current_speed)
			velocity.z = move_toward(velocity.z, 0, current_speed)
			
	
	move_and_slide()
