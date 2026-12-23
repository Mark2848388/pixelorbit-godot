extends CharacterBody2D
class_name RebornEnemy

signal defeated(enemy: Node2D, reward: int)

@export var max_health := 24.0
@export var move_speed := 72.0
var health := 24.0
var target: Node2D
var hit_flash := 0.0

func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 2
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 11.0
	shape.shape = circle
	add_child(shape)
	health = max_health
	queue_redraw()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target): return
	var direction := global_position.direction_to(target.global_position)
	velocity = direction * move_speed
	move_and_slide()
	hit_flash = maxf(0.0, hit_flash - delta)
	queue_redraw()

func take_damage(amount: float) -> void:
	health -= amount
	hit_flash = 0.12
	if health <= 0.0:
		defeated.emit(self, 8)
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var core := Color("#ff6b85") if hit_flash > 0.0 else Color("#ff496d")
	draw_circle(Vector2.ZERO, 12.0, Color("#341a35"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,-14),Vector2(12,0),Vector2(0,14),Vector2(-12,0)]), core)
	draw_circle(Vector2(0,-2), 3.0, Color("#fff0d6"))
