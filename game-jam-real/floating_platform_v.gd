extends AnimatableBody2D

@export var distance : float = 300
@export var speed : float = 150
@export var wait : float = 1

func _ready():
	var time = distance / speed
	var tween = create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_interval(wait)
	tween.tween_callback($Hum.play)
	tween.tween_property(self, "position:y", position.y + distance, time)
	tween.tween_callback($Hum.stop)
	tween.tween_interval(wait)
	tween.tween_callback($Hum.play)
	tween.tween_property(self, "position:y", position.y, time)
	tween.tween_callback($Hum.stop)
