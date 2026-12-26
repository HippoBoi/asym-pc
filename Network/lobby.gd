extends Node

const PORT = 7777;
const MAX_PLAYERS = 8;

func _ready() -> void:
	multiplayer.server_disconnected.connect(leave);
	multiplayer.connection_failed.connect(leave);

func host() -> void:
	var peer := ENetMultiplayerPeer.new();
	peer.create_server(PORT, MAX_PLAYERS);
	multiplayer.multiplayer_peer = peer;

func join() -> void:
	var peer := ENetMultiplayerPeer.new();
	peer.create_client("127.0.0.1", PORT);
	multiplayer.multiplayer_peer = peer;

func leave() -> void:
	multiplayer.multiplayer_peer = null;
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE;
	get_tree().change_scene_to_file("res://Scenes/title.tscn");
