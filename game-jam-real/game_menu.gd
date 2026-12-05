extends MenuButton

func _ready():
	get_popup().add_item("Restart")
	get_popup().add_item("Last Checkpoint")
	get_popup().add_item("Main Menu")
	get_popup().index_pressed.connect(_on_item_pressed)

func _on_item_pressed(index):
	if index == 0:
		GameState.checkpoint = null
		get_tree().reload_current_scene()
	elif index == 1:
		get_tree().reload_current_scene()
	else:
		get_tree().change_scene_to_file("res://menu.tscn")
