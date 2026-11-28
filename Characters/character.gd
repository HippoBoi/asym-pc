class_name PrototypeCharacter
extends CharacterBody3D

signal ability_used(slot: int)

@export_group("Movement")
@export var move_speed: float = 8.0
@export var acceleration: float = 35.0
@export var braking: float = 45.0
@export_range(0.0, 1.0) var air_control: float = 0.6
@export var turn_speed: float = 12.0
@export_group("Jump")
@export var jump_velocity: float = 9.0
@export var gravity: float = 24.0
@export var max_fall_speed: float = 40.0
@export_group("Camera")
@export var mouse_sensitivity: float = 0.003

@onready var visuals: Node3D = $Visuals
@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D

var shiftLockEnabled = true

func _ready() -> void:
	spring_arm.add_excluded_object(get_rid())

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shift_lock"):
		if (shiftLockEnabled):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
		shiftLockEnabled = not shiftLockEnabled;
	
	elif event is InputEventMouseMotion and shiftLockEnabled:
		camera_pivot.rotation.y -= event.relative.x * mouse_sensitivity
		spring_arm.rotation.x = clampf(
			spring_arm.rotation.x - event.relative.y * mouse_sensitivity,
			deg_to_rad(-65.0), deg_to_rad(45.0)
		)
	
	elif event.is_action_pressed("ability_1"):
		use_ability(1)
	
	elif event.is_action_pressed("ability_2"):
		use_ability(2)

func _physics_process(delta: float) -> void:
	var input_direction := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := camera_pivot.global_basis * Vector3(input_direction.x, 0.0, input_direction.y)
	direction.y = 0.0
	direction = direction.limit_length()
	
	var rate := acceleration if not input_direction.is_zero_approx() else braking
	
	if not is_on_floor():
		rate *= air_control
		velocity.y = maxf(velocity.y - gravity * delta, -max_fall_speed)
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	var horizontal := Vector2(velocity.x, velocity.z).move_toward(
		Vector2(direction.x, direction.z) * move_speed, rate * delta
	)
	
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	
	if not direction.is_zero_approx():
		visuals.rotation.y = lerp_angle(
			visuals.rotation.y, atan2(-direction.x, -direction.z),
			1.0 - exp(-turn_speed * delta)
		)
	move_and_slide()

func use_ability(slot: int) -> void:
	match slot:
		1:
			print("ability 1")
		2:
			print("ability 2")
		_:
			return
	ability_used.emit(slot)
