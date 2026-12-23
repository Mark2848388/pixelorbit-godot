extends Area2D
class_name RebornProjectile

@export var speed := 560.0
@export var damage := 12.0
var direction := Vector2.UP
var lifetime := 1.5

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)
	queue_redraw()

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0: queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 4.0, Color("#8be9ff"))
	draw_line(Vector2(0,7), Vector2(0,18), Color("#5bd6ff"), 3.0)
