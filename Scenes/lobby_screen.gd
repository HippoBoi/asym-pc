extends Control

@onready var playerList: VBoxContainer = $Content/PlayerList;
@onready var startButton: Button = $Content/Start;

func _ready() -> void:
	startButton.visible = multiplayer.is_server();
	Lobby.players_changed.connect(refresh);
	refresh();

func refresh() -> void:
	for child in playerList.get_children():
		child.queue_free();

	for id in Lobby.players:
		var label := Label.new();
		label.text = Lobby.players[id]["name"];
		playerList.add_child(label);

func _on_start_pressed():
	startButton.disabled = true;
	
	Lobby.start_match();
