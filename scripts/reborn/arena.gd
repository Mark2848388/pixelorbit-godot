extends Node2D
class_name RebornArena

signal enemy_defeated(position: Vector2, reward: int)
signal player_damaged(amount: float)

@export var spawn_interval := 2.4
@export var enemy_limit := 12
var elapsed := 0.0
var enemies: Array[Node2D] = []
var player: Node2D

func _ready() -> void:
	player = get_parent().get_node_or_null("Player")

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= spawn_interval and enemies.size() < enemy_limit:
		elapsed = 0.0
		_spawn_enemy()

func _spawn_enemy() -> void:
	if player == null: return
	var enemy := RebornEnemy.new()
	enemy.global_position = player.global_position + Vector2.RIGHT.rotated(randf() * TAU) * randf_range(360.0, 520.0)
	enemy.target = player
	enemy.defeated.connect(_on_enemy_defeated)
	get_parent().add_child(enemy)
	enemies.append(enemy)

func _on_enemy_defeated(enemy: Node2D, reward: int) -> void:
	enemies.erase(enemy)
	enemy_defeated.emit(enemy.global_position, reward)
