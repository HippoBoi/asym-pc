extends Control

func _on_host_pressed() -> void:
	get_tree().change_scene_to_file("res://test.tscn");
