extends CharacterBody2D
class_name RebornPlayer

signal health_changed(current: float, maximum: float)
signal fired

@export var move_speed := 245.0
@export var max_health := 100.0
@export var fire_rate := 0.22
var health := 100.0
var fire_timer := 0.0
var auto_fire := true
var aim_direction := Vector2.UP
var touch_move := Vector2.ZERO
var invulnerable := 0.0
var dash_cooldown := 0.0

func _ready() -> void:
	health = max_health
	collision_layer = 1
	collision_mask = 2
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 13.0
	shape.shape = circle
	add_child(shape)

func _physics_process(delta: float) -> void:
	fire_timer = maxf(0.0, fire_timer - delta)
	invulnerable = maxf(0.0, invulnerable - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	var keyboard := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var movement := keyboard if keyboard.length() > 0.1 else touch_move
	velocity = movement.normalized() * move_speed
	move_and_slide()
	if Input.is_action_just_pressed("dash") and dash_cooldown <= 0.0:
		velocity = (movement.normalized() if movement.length() > 0.1 else aim_direction) * 650.0
		move_and_slide()
		dash_cooldown = 1.1
	if Input.is_action_pressed("fire") or (auto_fire and is_instance_valid(get_tree().get_first_node_in_group("enemies"))):
		_try_fire()

func _try_fire() -> void:
	if fire_timer > 0.0: return
	fire_timer = fire_rate
	var target := _nearest_enemy()
	if target:
		aim_direction = global_position.direction_to(target.global_position)
	var shot := RebornProjectile.new()
	shot.global_position = global_position + aim_direction * 20.0
	shot.direction = aim_direction
	get_parent().add_child(shot)
	fired.emit()

func _nearest_enemy() -> Node2D:
	var best: Node2D
	var distance := 900.0
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and global_position.distance_to(node.global_position) < distance:
			best = node
			distance = global_position.distance_to(node.global_position)
	return best

func take_damage(amount: float) -> void:
	if invulnerable > 0.0: return
	health = maxf(0.0, health - amount)
	invulnerable = 0.45
	health_changed.emit(health, max_health)

func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(0,-19),Vector2(14,14),Vector2(0,8),Vector2(-14,14)]), Color("#7de5ff"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,-12),Vector2(5,7),Vector2(-5,7)]), Color("#e8fbff"))
