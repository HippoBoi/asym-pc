class_name PrototypeCharacter
extends CharacterBody3D

signal ability_used(slot: int)

@export_group("Movement")
@export var walk_speed: float = 4.0
@export var run_speed: float = 8.0
@export var acceleration: float = 35.0
@export var braking: float = 45.0
@export_range(0.0, 1.0) var air_control: float = 0.6
@export var turn_speed: float = 12.0
@export_group("Jump")
@export var jump_velocity: float = 11.0
@export var gravity: float = 24.0
@export var max_fall_speed: float = 40.0
@export var jump_cooldown: float = 1.5
@export_group("Camera")
@export var mouse_sensitivity: float = 0.003

@onready var visuals: Node3D = $Visuals
@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var crosshair: CanvasLayer = $Crosshair

var shiftLockEnabled = true;
var orbiting := false;
var orbitAnchor := Vector2.ZERO;

var spawnPosition := Vector3.ZERO;

var running := false;

var jumpCooldownLeft := 0.0;

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int());

func _ready() -> void:
	if (not is_multiplayer_authority()):
		set_physics_process(false);
		set_process_unhandled_input(false);
		return;

	spawnPosition = global_position;
	camera.current = true;
	spring_arm.add_excluded_object(get_rid());
	apply_mouse_mode();

func _unhandled_input(event: InputEvent) -> void:
	if (event.is_action_pressed("shift_lock")):
		shiftLockEnabled = not shiftLockEnabled;
		orbiting = false;
		apply_mouse_mode();

	elif (event.is_action_pressed("run_toggle")):
		running = not running;

	elif (event.is_action_pressed("right_click")) and not (shiftLockEnabled):
		orbiting = true;
		orbitAnchor = get_viewport().get_mouse_position();

	elif (event.is_action_released("right_click")):
		orbiting = false;

	elif (event is InputEventMouseMotion):
		if (shiftLockEnabled):
			rotate_camera(event.relative);
		
		elif (orbiting) and (Input.is_action_pressed("right_click")):
			var offset: Vector2 = event.position - orbitAnchor;
			
			if not (offset.is_zero_approx()):
				rotate_camera(offset);
				get_viewport().warp_mouse(orbitAnchor);

	elif event.is_action_pressed("ability_1"):
		use_ability(1)
	
	elif event.is_action_pressed("ability_2"):
		use_ability(2)

func _physics_process(delta: float) -> void:
	var input_direction := Input.get_vector("move_left", "move_right", "move_forward", "move_back");
	var direction := camera_pivot.global_basis * Vector3(input_direction.x, 0.0, input_direction.y);
	direction.y = 0.0;
	direction = direction.limit_length();
	
	var rate := acceleration if not input_direction.is_zero_approx() else braking;
	jumpCooldownLeft = maxf(jumpCooldownLeft - delta, 0.0);

	if not (is_on_floor()):
		rate *= air_control;
		apply_gravity(delta);
	elif (Input.is_action_just_pressed("jump") and jumpCooldownLeft <= 0.0):
		velocity.y = jump_velocity;
		jumpCooldownLeft = jump_cooldown;

	var horizontal := Vector2(velocity.x, velocity.z).move_toward(
		Vector2(direction.x, direction.z) * get_move_speed(), rate * delta
	);
	
	velocity.x = horizontal.x;
	velocity.z = horizontal.y;
	
	if not (direction.is_zero_approx()):
		visuals.rotation.y = lerp_angle(
			visuals.rotation.y, atan2(-direction.x, -direction.z),
			1.0 - exp(-turn_speed * delta)
		);
	
	move_and_slide();

	if (global_position.y < -15.0):
		global_position = spawnPosition;
		velocity = Vector3.ZERO;
		reset_physics_interpolation();

func get_move_speed():
	return run_speed if running else walk_speed;

func apply_gravity(delta: float):
	velocity.y = maxf(velocity.y - gravity * delta, -max_fall_speed);

func apply_mouse_mode() -> void:
	crosshair.visible = shiftLockEnabled;

	if (shiftLockEnabled):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED;
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE;

func rotate_camera(delta: Vector2) -> void:
	camera_pivot.rotation.y -= delta.x * mouse_sensitivity;
	spring_arm.rotation.x = clampf(
		spring_arm.rotation.x - delta.y * mouse_sensitivity,
		deg_to_rad(-65.0), deg_to_rad(45.0)
	);

func use_ability(slot: int) -> void:
	match slot:
		1:
			print("ability 1");
		2:
			print("ability 2");
		_:
			return;
	ability_used.emit(slot);
