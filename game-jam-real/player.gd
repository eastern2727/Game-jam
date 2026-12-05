extends CharacterBody2D

const BIG_RADIUS : float = 32
const SMALL_RADIUS : float = 16
const ART = preload("res://player.png")

enum size {
	BIG,
	SMALL
}
@export var bounce: float = 0.3
@export var min_bounce: float = 250.0
var current_size : size = size.BIG;

@export var speed : Vector2 = Vector2(0, 0)
@export var compressed_speed = Vector2(120, 0)

@export var gravity : float = 800.0
@export var blast_strength : float = 1.5
@export var push_strength : float = 10.0

@export var hard_hit_threshold : float = 450.0
@export var energy_bonus : float = 0.004
var energy : float = 0.0
@export var impact_energy : float = 2.0
@export var max_energy : float = 1000.0
@export var energy_decay : float = 5.0

@export var friction: float = 150.0
@export var drift : float = 150.0

var frame : int = 0
const NUM_FRAMES : int = 4;
var dx_accumulator : float = 0.0;
var last_target_x : float = 0.0;
var charge_percent : float = 0.0
var squeezed : bool = false
enum chargestate {
	none,
	low,
	medium,
	high,
}
var charge_state : chargestate = chargestate.none;

func _ready():
	if GameState.checkpoint != null:
		global_position = GameState.checkpoint
	$Sprite2D.set_region_enabled(true);
	$Sprite2D.set_region_rect(Rect2(0, 0, 32, 32))
	$Sprite2D.texture = ART
	set_size(size.BIG)

func _physics_process(delta : float):
	if position.y > 2000 or Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
		return

	velocity.y += gravity * delta
	
	var direction_x : float = Input.get_axis("left", "right")
	var top_speed : Vector2 = speed
	var compressing : bool = Input.is_action_pressed("compress") or squeezed
	if compressing:
		top_speed = compressed_speed
	if compressing and current_size == size.BIG:
		shrink()
	if not compressing and current_size == size.SMALL:
		puff_up()

	var target_x : float = top_speed.x * direction_x
	var accel : float = 1200.0
	if direction_x == 0.0 and is_on_floor():
		target_x = get_floor_normal().x * drift
	elif direction_x == 0.0:
		accel = friction
	
	if (sign(target_x) != sign(last_target_x)):
		dx_accumulator = 0.0
	last_target_x = target_x;
		
	velocity.x = move_toward(velocity.x, target_x, accel * delta)
	
	animate(velocity.x);
	
	var speed_before_hit = velocity
	move_and_slide()
	var bounced = false

	for i : int in get_slide_collision_count():
		var hit = get_slide_collision(i)
		var relative_speed = speed_before_hit - hit.get_collider_velocity()
		var hit_strength = -relative_speed.dot(hit.get_normal())
		if hit_strength >= hard_hit_threshold and not bounced:
			energy += (hit_strength - hard_hit_threshold) * impact_energy
			$ImpactSound.play()
		if hit_strength> min_bounce and not bounced:
			velocity+=hit.get_normal() *hit_strength*bounce
			bounced = true
	
	energy = min(energy, max_energy)

	energy = move_toward(energy, 0, energy_decay * delta)

func _process(_delta):
	queue_redraw()

func _draw():
	draw_rect(Rect2(-30, -50, 60, 8), Color.BLACK)
	draw_rect(Rect2(-30, -50, 60 * charge_percent, 8), Color.RED.lerp(Color.GREEN, charge_percent))

func animate(dx : float):
	dx_accumulator += dx;
	var diameter : float = $CollisionShape2D.shape.radius * 2.0;
	var frame_size : float = 32 if current_size == size.BIG else 16
	var dx_required : float = (PI * diameter) * 4.0;
	if (abs(dx_accumulator) >= dx_required):
		if (dx_accumulator > 0.0):
			frame = (frame + 1) % NUM_FRAMES;
		else:
			frame = frame - 1 if frame - 1 >= 0 else NUM_FRAMES - 1;
		dx_accumulator = 0.0
	
	
	var x_offset : float = (0 if current_size == size.BIG else 16) +frame * 32; 
	charge_percent = energy / max_energy;
	charge_state = clampi(floori(charge_percent * 4), 0, 3) as chargestate
	var y_offset : float = (3 - charge_state) * 64 + (0 if current_size == size.BIG else 48);
	$Sprite2D.set_region_rect(Rect2(x_offset, y_offset, frame_size, frame_size));
	

func set_size(new_size : size):
	current_size = new_size;
	var radius : float = BIG_RADIUS if new_size == size.BIG else SMALL_RADIUS;
	
	$Sprite2D.scale = Vector2.ONE*2
	$CollisionShape2D.shape.radius = radius

func shrink():
	$CompressSound.play()
	if is_on_floor():
		position.y += BIG_RADIUS - SMALL_RADIUS
	set_size(size.SMALL)

func blocked(dir : Vector2, reach : float):
	var hit = move_and_collide(dir * reach, true, 0.08, true)
	if hit and hit.get_normal().dot(-dir) > 0.9:
		return hit
	return null

func puff_up():
	$ExpandSound.play()
	var broke_wall : bool = false
	var power : float = max(energy * blast_strength, 250.0)
	for obj in $bounceArea.get_overlapping_bodies():
		if obj.has_method("take_blast"):
			obj.take_blast(power)
			if obj.is_queued_for_deletion():
				add_collision_exception_with(obj)
				broke_wall = true

	var reach = BIG_RADIUS - SMALL_RADIUS
	var push = Vector2.ZERO
	for dir in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var hit = blocked(dir, reach)
		if hit:
			var squeeze = reach - hit.get_travel().length()
			push -= dir * squeeze

	position += push
	set_size(size.BIG)
	if !broke_wall:
		velocity += push * push_strength * (1 + energy * energy_bonus)
	energy = 0

func get_hit(force : Vector2):
	velocity += force
	energy = min(energy + force.length() * 0.5, max_energy)
	
