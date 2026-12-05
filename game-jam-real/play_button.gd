extends Button

func _pressed():
	GameState.checkpoint = null
	get_tree().change_scene_to_file("res://main.tscn")
