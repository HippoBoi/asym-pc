extends Node3D

const CHARACTER_SCENE = preload("res://Characters/tails_character.tscn");

@onready var players: Node3D = $Players;

var loadedPlayers = 0;

func _ready() -> void:
	if (multiplayer.is_server()):
		multiplayer.peer_disconnected.connect(remove_character);

	player_loaded.rpc_id(1);

@rpc("any_peer", "call_local", "reliable")
func player_loaded():
	loadedPlayers += 1;

	if (loadedPlayers == Lobby.players.size()):
		for id in Lobby.players:
			spawn_character(id);

func spawn_character(id: int) -> void:
	var character := CHARACTER_SCENE.instantiate();
	character.name = str(id);
	character.position = Vector3(players.get_child_count() * 1.5, 0.1, 3.0);
	
	players.add_child(character, true);

func remove_character(id: int) -> void:
	players.get_node(str(id)).queue_free();
