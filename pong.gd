extends Node2D


const WIDTH := 960
const HEIGHT := 540
const PADDLE_W := 18
const PADDLE_H := 110
const MIN_PADDLE_H := 46
const BALL_SIZE := 18
const PORT := 5000
const WIN_SCORE := 8

var field_offset := Vector2(96, 54)
var paddle_h := float(PADDLE_H)
var left_y := (HEIGHT - PADDLE_H) / 2.0
var right_y := (HEIGHT - PADDLE_H) / 2.0
var ball_pos := Vector2(WIDTH / 2.0 - BALL_SIZE / 2.0, HEIGHT / 2.0 - BALL_SIZE / 2.0)
var ball_velocity := Vector2(430, 80)
var left_score := 0
var right_score := 0
var elapsed := 0.0
var difficulty_level := 0
var winner := 0
var mode := ""
var player_connected := false
var menu: Control
var status_label: Label
var ip_edit: LineEdit


func _ready() -> void:
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	multiplayer.peer_connected.connect(_on_peer_connected)
	_build_menu()


func _build_menu() -> void:
	menu = Control.new()
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu)

	var panel := ColorRect.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.color = Color("#090d1b")
	menu.add_child(panel)

	var title := Label.new()
	title.text = "NETWORK PONG"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(176, 90)
	title.size = Vector2(800, 70)
	title.add_theme_font_size_override("font_size", 52)
	title.add_theme_color_override("font_color", Color("#ffdc5c"))
	menu.add_child(title)

	var host_button := Button.new()
	host_button.text = "CREATE GAME"
	host_button.position = Vector2(376, 215)
	host_button.size = Vector2(400, 62)
	host_button.pressed.connect(_host_game)
	menu.add_child(host_button)

	var ip_label := Label.new()
	ip_label.text = "Host IP:"
	ip_label.position = Vector2(376, 315)
	ip_label.size = Vector2(120, 30)
	menu.add_child(ip_label)

	ip_edit = LineEdit.new()
	ip_edit.text = ""
	ip_edit.placeholder_text = "192.168.1.x"
	ip_edit.position = Vector2(476, 305)
	ip_edit.size = Vector2(300, 40)
	menu.add_child(ip_edit)

	var join_button := Button.new()
	join_button.text = "JOIN GAME"
	join_button.position = Vector2(376, 370)
	join_button.size = Vector2(400, 62)
	join_button.pressed.connect(_join_game)
	menu.add_child(join_button)

	var back_button := Button.new()
	back_button.text = "BACK"
	back_button.position = Vector2(376, 450)
	back_button.size = Vector2(400, 62)
	back_button.pressed.connect(func(): get_tree().change_scene_to_file("res://main.tscn"))
	menu.add_child(back_button)

	status_label = Label.new()
	status_label.text = ""
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.position = Vector2(226, 535)
	status_label.size = Vector2(700, 30)
	menu.add_child(status_label)


func _host_game() -> void:
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_server(PORT)
	if error != OK:
		status_label.text = "Не удалось создать сервер: " + str(error)
		return
	multiplayer.multiplayer_peer = peer
	mode = "host"
	player_connected = false
	status_label.text = "Host запущен. Ожидание игрока..."
	menu.visible = false
	_reset_match()


func _join_game() -> void:
	var address := ip_edit.text.strip_edges()
	if address.is_empty():
		status_label.text = "Введите IP хоста"
		return
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_client(address, PORT)
	if error != OK:
		status_label.text = "Не удалось подключиться: " + str(error)
		return
	multiplayer.multiplayer_peer = peer
	mode = "join"
	status_label.text = "Подключение..."


func _on_connected_to_server() -> void:
	status_label.text = "Подключено"
	menu.visible = false


func _on_connection_failed() -> void:
	status_label.text = "Не удалось подключиться"
	menu.visible = true


func _on_server_disconnected() -> void:
	status_label.text = "Соединение с хостом потеряно"
	menu.visible = true


func _on_peer_connected(_id: int) -> void:
	if multiplayer.is_server():
		player_connected = true
		status_label.text = "Игрок 2 подключился"


func _reset_match() -> void:
	paddle_h = PADDLE_H
	left_y = (HEIGHT - PADDLE_H) / 2.0
	right_y = (HEIGHT - PADDLE_H) / 2.0
	left_score = 0
	right_score = 0
	elapsed = 0.0
	difficulty_level = 0
	winner = 0
	_reset_ball(1 if randi() % 2 == 0 else -1)


func _reset_ball(direction: int) -> void:
	var angle := randf_range(-0.55, 0.55)
	ball_pos = Vector2(WIDTH / 2.0 - BALL_SIZE / 2.0, HEIGHT / 2.0 - BALL_SIZE / 2.0)
	ball_velocity = Vector2(direction * 352, sin(angle) * 430)


func _process(delta: float) -> void:
	if multiplayer.multiplayer_peer == null:
		return

	if mode == "host" and multiplayer.is_server():
		_process_host(delta)
	elif mode == "join" and not multiplayer.is_server():
		_process_join(delta)

	queue_redraw()


func _process_host(delta: float) -> void:
	if player_connected and winner == 0:
		elapsed += delta
		var new_level := int(elapsed / 3.0)
		if new_level > difficulty_level:
			difficulty_level = new_level
			paddle_h = max(float(MIN_PADDLE_H), float(PADDLE_H - difficulty_level * 14))
			ball_velocity *= 1.12

		if Input.is_key_pressed(KEY_W):
			left_y -= 520.0 * delta
		if Input.is_key_pressed(KEY_S):
			left_y += 520.0 * delta
		left_y = clamp(left_y, 0.0, HEIGHT - paddle_h)
		right_y = clamp(right_y, 0.0, HEIGHT - paddle_h)

		ball_pos += ball_velocity * delta
		if ball_pos.y <= 0:
			ball_pos.y = 0
			ball_velocity.y = abs(ball_velocity.y)
		elif ball_pos.y >= HEIGHT - BALL_SIZE:
			ball_pos.y = HEIGHT - BALL_SIZE
			ball_velocity.y = -abs(ball_velocity.y)

		var left_rect := Rect2(35, left_y, PADDLE_W, paddle_h)
		var right_rect := Rect2(WIDTH - 35 - PADDLE_W, right_y, PADDLE_W, paddle_h)
		var ball_rect := Rect2(ball_pos.x, ball_pos.y, BALL_SIZE, BALL_SIZE)
		if ball_rect.intersects(left_rect) and ball_velocity.x < 0:
			ball_pos.x = left_rect.end.x
			ball_velocity.x = abs(ball_velocity.x) * 1.035
			ball_velocity.y += (ball_rect.get_center().y - left_rect.get_center().y) * 3.1
		if ball_rect.intersects(right_rect) and ball_velocity.x > 0:
			ball_pos.x = right_rect.position.x - BALL_SIZE
			ball_velocity.x = -abs(ball_velocity.x) * 1.035
			ball_velocity.y += (ball_rect.get_center().y - right_rect.get_center().y) * 3.1

		if ball_pos.x < -BALL_SIZE:
			right_score += 1
			_reset_ball(1)
		elif ball_pos.x > WIDTH:
			left_score += 1
			_reset_ball(-1)

		if left_score >= WIN_SCORE:
			winner = 1
		elif right_score >= WIN_SCORE:
			winner = 2

	rpc("_receive_state", left_y, right_y, ball_pos.x, ball_pos.y,
		left_score, right_score, paddle_h, elapsed, winner)


func _process_join(delta: float) -> void:
	var direction := 0.0
	if Input.is_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"):
		direction -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"):
		direction += 1.0
	right_y = clamp(right_y + direction * 520.0 * delta, 0.0, HEIGHT - paddle_h)
	rpc_id(1, "_receive_right_paddle", right_y)


@rpc("any_peer", "call_remote", "unreliable")
func _receive_right_paddle(y: float) -> void:
	if multiplayer.is_server():
		right_y = clamp(y, 0.0, HEIGHT - paddle_h)


@rpc("authority", "call_remote", "unreliable")
func _receive_state(new_left_y: float, new_right_y: float, ball_x: float, ball_y: float,
		new_left_score: int, new_right_score: int, new_paddle_h: float,
		new_elapsed: float, new_winner: int) -> void:
	left_y = new_left_y
	right_y = new_right_y
	ball_pos = Vector2(ball_x, ball_y)
	left_score = new_left_score
	right_score = new_right_score
	paddle_h = new_paddle_h
	elapsed = new_elapsed
	winner = new_winner


func _draw() -> void:
	if menu != null and menu.visible:
		return

	var o := field_offset
	draw_rect(Rect2(o, Vector2(WIDTH, HEIGHT)), Color("#080c18"))
	draw_rect(Rect2(o + Vector2(WIDTH / 2.0 - 220, 0), Vector2(440, HEIGHT)), Color("#13284b"))
	draw_circle(o + Vector2(WIDTH / 2.0, HEIGHT / 2.0), 72, Color("#234d82"))
	draw_line(o + Vector2(WIDTH / 2.0, 0), o + Vector2(WIDTH / 2.0, HEIGHT), Color("#536991"), 3)
	for y in range(18, HEIGHT, 38):
		draw_rect(Rect2(o + Vector2(WIDTH / 2.0 - 2, y), Vector2(4, 20)), Color("#6c7ea0"))

	draw_rect(Rect2(o + Vector2(35, left_y), Vector2(PADDLE_W, paddle_h)), Color("#5be1ff"))
	draw_rect(Rect2(o + Vector2(WIDTH - 35 - PADDLE_W, right_y), Vector2(PADDLE_W, paddle_h)), Color("#ff7191"))
	draw_rect(Rect2(o + ball_pos, Vector2(BALL_SIZE, BALL_SIZE)), Color("#ffdc5c"))

	var font := ThemeDB.fallback_font
	draw_string(font, o + Vector2(WIDTH / 4.0 - 10, 58), str(left_score), HORIZONTAL_ALIGNMENT_LEFT, -1, 52)
	draw_string(font, o + Vector2(3 * WIDTH / 4.0 - 10, 58), str(right_score), HORIZONTAL_ALIGNMENT_LEFT, -1, 52)

	if winner != 0:
		draw_rect(Rect2(o, Vector2(WIDTH, HEIGHT)), Color(0.02, 0.03, 0.07, 0.86))
		draw_string(font, o + Vector2(WIDTH / 2.0 - 180, HEIGHT / 2.0), "PLAYER " + str(winner) + " WINS",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 48)
