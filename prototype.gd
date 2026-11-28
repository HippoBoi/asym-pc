extends Node3D

@onready var character: PrototypeCharacter = $Character
@onready var spawnTransform: Transform3D = character.global_transform

func _physics_process(_delta: float) -> void:
	if character.global_position.y < -15.0:
		character.global_transform = spawnTransform
		character.velocity = Vector3.ZERO
		character.reset_physics_interpolation()
