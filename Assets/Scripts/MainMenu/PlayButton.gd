extends Button

func _on_pressed() -> void:
	print("play button pressed")
	get_tree().change_scene_to_file("res://Assets/Scenes/Game.tscn")
