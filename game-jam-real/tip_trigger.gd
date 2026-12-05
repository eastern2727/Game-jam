extends Area2D

@export var tip : Label

func _ready():
	tip.visible = GameState.show_tip
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "Player":
		GameState.show_tip = true
		tip.show()
