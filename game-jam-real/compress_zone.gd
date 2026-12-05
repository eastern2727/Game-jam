extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.name == "Player":
		body.squeezed = true

func _on_body_exited(body):
	if body.name == "Player":
		body.squeezed = false
