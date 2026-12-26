extends Control

func _on_host_pressed() -> void:
	Lobby.host();
	get_tree().change_scene_to_file("res://test.tscn");

func _on_join_pressed() -> void:
	Lobby.join();
	get_tree().change_scene_to_file("res://test.tscn");
