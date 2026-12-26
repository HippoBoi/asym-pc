extends PrototypeCharacter

const flyAscend = 4.0;
const flyDescend = 2.0;
const flyDuration = 4.0;
const flyCooldown = 10.0;
const flySpeed = 9.0;

var flying = false;
var flyTimeLeft = 0.0;
var flyCooldownLeft = 0.0;

@onready var flyBar = $FlyBar;
@onready var flyFill = $FlyBar/Fill;

func _physics_process(delta: float):
	super(delta);
	flyCooldownLeft = maxf(flyCooldownLeft - delta, 0.0);

	if (flying and Input.is_action_pressed("jump")):
		flyTimeLeft -= delta;

	if (flying and (is_on_floor() or flyTimeLeft <= 0.0)):
		end_fly();

	flyBar.visible = flying;
	flyFill.scale.y = flyTimeLeft / flyDuration;

func get_move_speed():
	return flySpeed if flying else super();

func apply_gravity(delta: float):
	if (flying):
		var target = flyAscend if Input.is_action_pressed("jump") else -flyDescend;
		velocity.y = move_toward(velocity.y, target, gravity * delta);
	else:
		super(delta);

func use_ability(slot: int):
	if (slot == 1):
		toggle_fly();

	super(slot);

func toggle_fly():
	if (flying):
		end_fly();
	elif (flyCooldownLeft <= 0.0):
		flying = true;
		flyTimeLeft = flyDuration;

		if (is_on_floor()):
			velocity.y = jump_velocity;

func end_fly():
	flying = false;
	flyCooldownLeft = flyCooldown;
