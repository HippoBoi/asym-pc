extends Control

@onready var nameField: LineEdit = $Buttons/Buttons/NameField;

func _on_host_pressed() -> void:
	Lobby.host(nameField.text);
	get_tree().change_scene_to_file("res://Scenes/lobby_screen.tscn");

func _on_join_pressed() -> void:
	Lobby.join(nameField.text);
	get_tree().change_scene_to_file("res://Scenes/lobby_screen.tscn");
