extends Node3D

const CHARACTER_SCENE = preload("res://Characters/tails_character.tscn");

@onready var players: Node3D = $Players;

func _ready() -> void:
	if (not multiplayer.is_server()):
		return;

	multiplayer.peer_connected.connect(spawn_character);
	multiplayer.peer_disconnected.connect(remove_character);
	spawn_character(1);

func spawn_character(id: int) -> void:
	var character := CHARACTER_SCENE.instantiate();
	character.name = str(id);
	character.position = Vector3(players.get_child_count() * 1.5, 0.1, 3.0);
	players.add_child(character, true);

func remove_character(id: int) -> void:
	players.get_node(str(id)).queue_free();
