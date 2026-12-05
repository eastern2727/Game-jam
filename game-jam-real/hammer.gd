extends AnimatableBody2D

@export var angle : float = 50
@export var swing_time : float = 1.2

func _ready():
	$Sprite2D.set_region_rect(Rect2(64 * RandomNumberGenerator.new().randi_range(0, 1), 0, 64, 64))
	
	rotation_degrees = -angle
	var tween = create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_trans(Tween.TRANS_SINE)
	tween.tween_callback($Whoosh.play)
	tween.tween_property(self, "rotation_degrees", angle, swing_time)
	tween.tween_callback($Whoosh.play)
	tween.tween_property(self, "rotation_degrees", -angle, swing_time)
