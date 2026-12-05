extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "Player":
		if GameState.checkpoint != global_position:
			$Sound.play()
		GameState.checkpoint = global_position
		$Sprite2D.region_rect = Rect2(32, 0, 32, 64)
