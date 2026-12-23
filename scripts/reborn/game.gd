extends Node2D

var player: RebornPlayer
var arena: RebornArena
var score := 0
var credits := 0
var elapsed := 0.0
var hud: CanvasLayer
var status_label: Label
var health_bar: ProgressBar
var score_label: Label
var auto_button: Button
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var joystick_active := false

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#080b18"))
	_build_world()
	_build_hud()

func _process(delta: float) -> void:
	elapsed += delta
	if is_instance_valid(status_label):
		status_label.text = "SECTOR 01  •  %02d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]

func _build_world() -> void:
	for i in range(90):
		var star := Node2D.new()
		star.position = Vector2(randf_range(-1000,1000),randf_range(-1000,1000))
		add_child(star)
		var dot := ColorRect.new()
		dot.color = Color(0.35,0.65,0.9,randf_range(0.25,0.8))
		dot.size = Vector2.ONE * randf_range(1.0,2.4)
		star.add_child(dot)
	player = RebornPlayer.new()
	player.name = "Player"
	add_child(player)
	player.health_changed.connect(_on_health_changed)
	arena = RebornArena.new()
	add_child(arena)
	arena.enemy_defeated.connect(_on_enemy_defeated)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	player.add_child(camera)
	camera.enabled = true

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var panel := PanelContainer.new()
	panel.position = Vector2(14,14)
	panel.custom_minimum_size = Vector2(245,72)
	hud.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	status_label = Label.new()
	status_label.text = "SECTOR 01"
	column.add_child(status_label)
	health_bar = ProgressBar.new()
	health_bar.max_value = player.max_health
	health_bar.value = player.health
	health_bar.show_percentage = false
	column.add_child(health_bar)
	score_label = Label.new()
	score_label.text = "CREDITS  0     ELIMS  0"
	column.add_child(score_label)
	var controls := HBoxContainer.new()
	controls.anchor_left = 1.0
	controls.anchor_top = 1.0
	controls.anchor_right = 1.0
	controls.anchor_bottom = 1.0
	controls.position = Vector2(-190,-95)
	hud.add_child(controls)
	auto_button = Button.new()
	auto_button.text = "AUTO: ON"
	auto_button.pressed.connect(_toggle_auto)
	controls.add_child(auto_button)
	var dash_button := Button.new()
	dash_button.text = "DASH"
	dash_button.pressed.connect(_dash)
	controls.add_child(dash_button)
	var fire_button := Button.new()
	fire_button.text = "FIRE"
	fire_button.button_down.connect(func(): Input.action_press("fire"))
	fire_button.button_up.connect(func(): Input.action_release("fire"))
	controls.add_child(fire_button)

func _toggle_auto() -> void:
	player.auto_fire = not player.auto_fire
	auto_button.text = "AUTO: ON" if player.auto_fire else "AUTO: OFF"

func _dash() -> void:
	Input.action_press("dash")
	await get_tree().create_timer(0.08).timeout
	Input.action_release("dash")

func _on_health_changed(current: float, maximum: float) -> void:
	health_bar.max_value = maximum
	health_bar.value = current

func _on_enemy_defeated(_position: Vector2, reward: int) -> void:
	score += 1
	credits += reward
	score_label.text = "CREDITS  %d     ELIMS  %d" % [credits,score]
