extends Node2D


const PLAYER_SCRIPT := preload("res://red_ball_player.gd")

var player: CharacterBody2D
var hp := 3
var enemies: Array[Area2D] = []
var enemy_alive: Dictionary = {}
var invulnerable := 0.0
var finished := false
var hp_label: Label
var status_label: Label
var camera: Camera2D
var music_player: AudioStreamPlayer
var effect_player: AudioStreamPlayer
var particle_layer: Node2D


func _ready() -> void:
	_build_level()
	_build_player()
	_build_ui()
	_build_audio()
	_build_particle_layer()


func _build_level() -> void:
	_create_platform(60, 520, 470)
	_create_platform(690, 520, 520)
	_create_platform(1280, 520, 500)
	_create_platform(1880, 520, 560)
	_create_platform(2450, 520, 420)

	_create_platform(390, 410, 150)
	_create_platform(720, 350, 170)
	_create_platform(1030, 420, 180)
	_create_platform(1370, 340, 180)
	_create_platform(1770, 410, 170)
	_create_platform(2110, 330, 190)

	_create_spikes(620, 504, 5)
	_create_spikes(1190, 504, 4)
	_create_spikes(1690, 504, 5)
	_create_spikes(2290, 504, 4)

	_create_enemy(820, 486, "enemy_1")
	_create_enemy(1470, 486, "enemy_2")
	_create_enemy(2170, 486, "enemy_3")

	_create_finish(2600, 430)


func _create_platform(x: float, y: float, width: float) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(x, y)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, 32)
	collision.shape = shape
	body.add_child(collision)

	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-width / 2.0, -16),
		Vector2(width / 2.0, -16),
		Vector2(width / 2.0 - 8, 16),
		Vector2(-width / 2.0 + 8, 16),
	])
	visual.color = Color("#48577d")
	body.add_child(visual)

	var top := Polygon2D.new()
	top.polygon = PackedVector2Array([
		Vector2(-width / 2.0, -16),
		Vector2(width / 2.0, -16),
		Vector2(width / 2.0 - 8, -8),
		Vector2(-width / 2.0 + 8, -8),
	])
	top.color = Color("#7d92c7")
	body.add_child(top)
	add_child(body)


func _create_spikes(x: float, y: float, count: int) -> void:
	var spikes := Area2D.new()
	spikes.name = "spikes"
	spikes.position = Vector2(x, y)
	spikes.add_to_group("hazards")
	spikes.set_meta("spike_count", count)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(count * 18.0, 18)
	collision.shape = shape
	collision.position = Vector2((count - 1) * 9.0, -10)
	spikes.add_child(collision)

	var visual := Node2D.new()
	var offset := -((count - 1) * 9.0)
	visual.position = Vector2(offset, 0)
	for i in count:
		var start_x := i * 18.0
		var spike := Polygon2D.new()
		spike.polygon = PackedVector2Array([
			Vector2(start_x, 0),
			Vector2(start_x + 9, -22),
			Vector2(start_x + 18, 0),
		])
		spike.color = Color("#d9e2ef")
		spike.z_index = 20
		visual.add_child(spike)
	visual.z_index = 20
	spikes.add_child(visual)
	spikes.z_index = 20
	add_child(spikes)


func _create_enemy(x: float, y: float, id: String) -> void:
	var enemy := Area2D.new()
	enemy.name = id
	enemy.position = Vector2(x, y)
	enemy.add_to_group("enemies")

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(44, 34)
	collision.shape = shape
	enemy.add_child(collision)

	var visual := Node2D.new()
	enemy.add_child(visual)

	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([
		Vector2(-22, -17),
		Vector2(22, -17),
		Vector2(22, 17),
		Vector2(-22, 17),
	])
	body.color = Color("#e0a33a")
	visual.add_child(body)

	var eye_left := Polygon2D.new()
	eye_left.polygon = PackedVector2Array([Vector2(-13, -6), Vector2(-5, -6), Vector2(-5, 2), Vector2(-13, 2)])
	eye_left.color = Color("#20263b")
	visual.add_child(eye_left)

	var eye_right := Polygon2D.new()
	eye_right.polygon = PackedVector2Array([Vector2(5, -6), Vector2(13, -6), Vector2(13, 2), Vector2(5, 2)])
	eye_right.color = Color("#20263b")
	visual.add_child(eye_right)

	enemy.set_meta("alive", true)
	enemy_alive[id] = true
	enemies.append(enemy)
	add_child(enemy)


func _create_finish(x: float, y: float) -> void:
	var finish := Area2D.new()
	finish.name = "Finish"
	finish.position = Vector2(x, y)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(50, 180)
	collision.shape = shape
	finish.add_child(collision)

	var pole := Polygon2D.new()
	pole.polygon = PackedVector2Array([Vector2(-4, -90), Vector2(4, -90), Vector2(4, 90), Vector2(-4, 90)])
	pole.color = Color("#e9edf7")
	finish.add_child(pole)

	var flag := Polygon2D.new()
	flag.polygon = PackedVector2Array([Vector2(4, -86), Vector2(70, -66), Vector2(4, -42)])
	flag.color = Color("#59d394")
	finish.add_child(flag)
	add_child(finish)


func _build_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector2(80, 430)

	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 18
	collision.shape = shape
	player.add_child(collision)
	add_child(player)

	camera = Camera2D.new()
	camera.enabled = true
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8
	player.add_child(camera)


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)

	hp_label = Label.new()
	hp_label.text = "♥ ♥ ♥"
	hp_label.position = Vector2(30, 25)
	hp_label.add_theme_font_size_override("font_size", 28)
	hp_label.add_theme_color_override("font_color", Color("#ff4059"))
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


func _build_audio() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "ForestMusic"
	music_player.volume_db = -12
	if ResourceLoader.exists("res://forest_theme.wav"):
		music_player.stream = load("res://forest_theme.wav")
	add_child(music_player)
	music_player.play()

	effect_player = AudioStreamPlayer.new()
	effect_player.name = "Effects"
	effect_player.volume_db = -4
	add_child(effect_player)


func _build_particle_layer() -> void:
	particle_layer = Node2D.new()
	particle_layer.name = "Effects"
	particle_layer.z_index = 100
	add_child(particle_layer)


func _spawn_particles(pos: Vector2, color: Color, amount: int = 18) -> void:
	var particles := CPUParticles2D.new()
	particles.position = pos
	particles.one_shot = true
	particles.amount = amount
	particles.lifetime = 0.55
	particles.explosiveness = 0.85
	particles.direction = Vector2.UP
	particles.spread = 180
	particles.initial_velocity_min = 70
	particles.initial_velocity_max = 210
	particles.scale_amount_min = 3
	particles.scale_amount_max = 7
	particles.color = color
	particle_layer.add_child(particles)
	particles.emitting = true
	particles.finished.connect(particles.queue_free)


func _play_effect(frequency: float, duration: float = 0.12) -> void:
	var sample_count := int(44100 * duration)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 44100
	stream.stereo = false
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i in sample_count:
		var envelope := 1.0 - float(i) / sample_count
		var sample := int(sin(TAU * frequency * i / 44100.0) * 10000 * envelope)
		data[i * 2] = sample & 0xff
		data[i * 2 + 1] = (sample >> 8) & 0xff
	stream.data = data
	effect_player.stream = stream
	effect_player.play()


func _physics_process(delta: float) -> void:
	if player == null:
		return

	invulnerable = max(0.0, invulnerable - delta)
	if player.global_position.y > 760:
		_take_damage(true)

	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var id := enemy.name
		if not enemy_alive.get(id, false):
			continue
		var enemy_rect := Rect2(enemy.global_position - Vector2(22, 17), Vector2(44, 34))
		var player_rect := Rect2(player.global_position - Vector2(18, 18), Vector2(36, 36))
		if not enemy_rect.intersects(player_rect):
			continue

		if player.velocity.y > 120 and player.global_position.y < enemy.global_position.y - 8:
			enemy_alive[id] = false
			enemy.queue_free()
			player.velocity.y = -420
			status_label.text = "Враг уничтожен"
			_spawn_particles(enemy.global_position, Color("#ffd166"))
			_play_effect(330)
		elif invulnerable <= 0:
			_take_damage(false)

	for spikes in get_tree().get_nodes_in_group("hazards"):
		if not is_instance_valid(spikes):
			continue
		var spike_count := int(spikes.get_meta("spike_count", 1))
		var hazard_rect := Rect2(
			spikes.global_position - Vector2(9, 22),
			Vector2(spike_count * 18.0, 22)
		)
		var player_rect := Rect2(player.global_position - Vector2(18, 18), Vector2(36, 36))
		if hazard_rect.intersects(player_rect):
			if invulnerable <= 0:
				_take_damage(false)


func _take_damage(respawn: bool) -> void:
	hp -= 1
	_update_hearts()
	invulnerable = 1.2
	status_label.text = "Получен урон"
	_spawn_particles(player.global_position, Color("#ff4059"), 24)
	_play_effect(110, 0.18)
	if hp <= 0:
		hp = 3
		_update_hearts()
		status_label.text = "Поражение — перезапуск"
		player.velocity = Vector2.ZERO
		player.global_position = Vector2(80, 430)
	elif respawn:
		player.velocity = Vector2.ZERO
		player.global_position = Vector2(80, 430)
	else:
		# Ordinary damage should not move or teleport the player.
		pass


func _update_hearts() -> void:
	var text := ""
	for i in 3:
		text += "♥ " if i < hp else "♡ "
	hp_label.text = text.strip_edges()


func _draw() -> void:
	draw_rect(Rect2(-500, -300, 3600, 1200), Color("#07191a"))
	draw_rect(Rect2(-500, 330, 3600, 590), Color("#173c30"))
	for i in 18:
		var x := -400 + i * 210
		draw_circle(Vector2(x, 390), 95, Color("#1f5738"))
		draw_circle(Vector2(x + 55, 365), 70, Color("#287147"))
		draw_rect(Rect2(x - 12, 390, 24, 140), Color("#4b3427"))
	draw_rect(Rect2(2550, 350, 150, 22), Color("#59d394"))
