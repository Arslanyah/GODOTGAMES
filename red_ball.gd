extends Node2D


const PLAYER_SCENE_SCRIPT := preload("res://red_ball_player.gd")

var player: CharacterBody2D
var hp := 3
var checkpoints: Dictionary = {}
var enemies: Array[Area2D] = []
var enemy_alive: Dictionary = {}
var finish_x := 2500.0
var invulnerable := 0.0
var ui: CanvasLayer
var hp_label: Label
var status_label: Label


func _ready() -> void:
	position = Vector2.ZERO
	_build_level()
	_build_ui()


func _build_level() -> void:
	_create_ground(-100, 420, 520)
	_create_ground(520, 420, 170)
	_create_ground(790, 420, 400)
	_create_ground(1290, 420, 420)
	_create_ground(1810, 420, 690)

	_create_platform(350, 330, 170)
	_create_platform(710, 290, 140)
	_create_platform(1080, 340, 170)
	_create_platform(1450, 300, 180)
	_create_platform(1840, 330, 170)

	_create_enemy(560, 384, "enemy_1")
	_create_enemy(930, 384, "enemy_2")
	_create_enemy(1510, 384, "enemy_3")
	_create_enemy(1960, 384, "enemy_4")

	player = CharacterBody2D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCENE_SCRIPT)
	player.position = Vector2(80, 350)
	var player_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18
	player_shape.shape = circle
	player.add_child(player_shape)
	add_child(player)

	var camera := Camera2D.new()
	camera.enabled = true
	camera.make_current()
	player.add_child(camera)


func _create_ground(x: float, y: float, width: float) -> void:
	_create_static_box(x, y, width, 180, Color("#2b3558"))


func _create_platform(x: float, y: float, width: float) -> void:
	_create_static_box(x, y, width, 28, Color("#59668f"))


func _create_static_box(x: float, y: float, width: float, height: float, color: Color) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(x, y)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width, height)
	shape.shape = rect
	body.add_child(shape)

	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-width / 2.0, -height / 2.0),
		Vector2(width / 2.0, -height / 2.0),
		Vector2(width / 2.0, height / 2.0),
		Vector2(-width / 2.0, height / 2.0),
	])
	visual.color = color
	body.add_child(visual)
	visual.position = Vector2.ZERO

	shape.position = Vector2.ZERO
	add_child(body)


func _create_enemy(x: float, y: float, id: String) -> void:
	var enemy := Area2D.new()
	enemy.name = id
	enemy.position = Vector2(x, y)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 36)
	shape.shape = rect
	enemy.add_child(shape)

	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-20, -18),
		Vector2(20, -18),
		Vector2(20, 18),
		Vector2(-20, 18),
	])
	visual.color = Color("#ffd166")
	enemy.add_child(visual)
	enemy.set_meta("alive", true)
	enemies.append(enemy)
	enemy_alive[id] = true
	add_child(enemy)


func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)

	hp_label = Label.new()
	hp_label.text = "HP: 3"
	hp_label.position = Vector2(30, 25)
	hp_label.add_theme_font_size_override("font_size", 28)
	hp_label.add_theme_color_override("font_color", Color("#ffffff"))
	ui.add_child(hp_label)

	status_label = Label.new()
	status_label.text = "A/D - движение  |  ПРОБЕЛ - прыжок"
	status_label.position = Vector2(30, 70)
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.add_theme_color_override("font_color", Color("#dbe3ff"))
	ui.add_child(status_label)

	var back := Button.new()
	back.text = "В лаунчер"
	back.position = Vector2(980, 20)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://main.tscn"))
	ui.add_child(back)


func _physics_process(delta: float) -> void:
	if player == null:
		return
	invulnerable = max(0.0, invulnerable - delta)

	if player.global_position.y > 720:
		_take_damage(true)

	for enemy in enemies:
		var id := enemy.name
		if not enemy_alive.get(id, false):
			continue
		var enemy_rect := Rect2(enemy.global_position - Vector2(20, 18), Vector2(40, 36))
		var player_rect := Rect2(player.global_position - Vector2(18, 18), Vector2(36, 36))
		if not enemy_rect.intersects(player_rect):
			continue

		var player_bottom := player_rect.end.y
		if player.velocity.y > 80 and player_bottom - player.velocity.y * 0.05 <= enemy_rect.position.y + 8:
			enemy_alive[id] = false
			enemy.visible = false
			enemy.process_mode = Node.PROCESS_MODE_DISABLED
			player.velocity.y = -420
			status_label.text = "Враг уничтожен"
		elif invulnerable <= 0:
			_take_damage(false)

	if player.global_position.x >= finish_x:
		status_label.text = "Уровень пройден!"


func _take_damage(respawn: bool) -> void:
	hp -= 1
	hp_label.text = "HP: " + str(hp)
	invulnerable = 1.2
	if hp <= 0:
		hp = 3
		hp_label.text = "HP: 3"
		status_label.text = "Поражение — перезапуск"
	player.velocity = Vector2.ZERO
	player.global_position = Vector2(80, 350)


func _draw() -> void:
	draw_rect(Rect2(-300, -100, 3100, 900), Color("#10162b"))
	draw_rect(Rect2(2150, 360, 350, 60), Color("#ffd166"))
	for x in range(420, 1800, 100):
		draw_rect(Rect2(x, 500, 55, 18), Color("#ff6b81"))
