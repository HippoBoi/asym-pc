extends Node

signal players_changed;

const PORT = 7777;
const MAX_PLAYERS = 8;

var players := {};
var localName := "";

func _ready() -> void:
	multiplayer.connected_to_server.connect(on_connected);
	multiplayer.peer_disconnected.connect(on_peer_disconnected);
	multiplayer.server_disconnected.connect(leave);
	multiplayer.connection_failed.connect(leave);

func host(playerName: String) -> void:
	var peer := ENetMultiplayerPeer.new();
	peer.create_server(PORT, MAX_PLAYERS);
	
	multiplayer.multiplayer_peer = peer;
	players[1] = {"name": playerName, "killer": false};

func join(playerName: String) -> void:
	var peer := ENetMultiplayerPeer.new();
	peer.create_client("127.0.0.1", PORT);
	
	multiplayer.multiplayer_peer = peer;
	
	localName = playerName;

func leave() -> void:
	players.clear();
	multiplayer.multiplayer_peer = null;
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE;
	
	get_tree().change_scene_to_file("res://Scenes/title.tscn");

func on_connected():
	register_player.rpc_id(1, localName);

func on_peer_disconnected(id: int):
	if (multiplayer.is_server()):
		players.erase(id);
		sync_players.rpc(players);

func start_match():
	multiplayer.multiplayer_peer.refuse_new_connections = true;
	players[players.keys().pick_random()]["killer"] = true;
	
	sync_players.rpc(players);
	load_match.rpc();

@rpc("any_peer", "reliable")
func register_player(playerName: String):
	players[multiplayer.get_remote_sender_id()] = {"name": playerName, "killer": false};
	sync_players.rpc(players);

@rpc("authority", "call_local", "reliable")
func sync_players(newPlayers: Dictionary):
	players = newPlayers;
	players_changed.emit();

@rpc("authority", "call_local", "reliable")
func load_match():
	get_tree().change_scene_to_file("res://test.tscn");
