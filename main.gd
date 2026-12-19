extends Control


var status_label: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var background := ColorRect.new()
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.color = Color("#0b1020")
	add_child(background)

	var title := Label.new()
	title.text = "GAME ARCADE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 70)
	title.size = Vector2(1152, 70)
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color("#ffd95a"))
	add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Выберите игру"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.position = Vector2(0, 145)
	subtitle.size = Vector2(1152, 40)
	subtitle.add_theme_font_size_override("font_size", 24)
	subtitle.add_theme_color_override("font_color", Color("#bdc9e3"))
	add_child(subtitle)

	_create_game_button("1  PING PONG", Vector2(326, 240), Color("#36d399"), _on_pong_pressed)
	_create_game_button("2  RED BALL", Vector2(326, 335), Color("#5b83ff"), _on_red_ball_pressed)
	_create_game_button("3  НЕИЗВЕСТНАЯ ИГРА", Vector2(326, 430), Color("#9b72cf"), func(): _show_status("Игра 3: идея пока не выбрана"))

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.position = Vector2(176, 535)
	status_label.size = Vector2(800, 45)
	status_label.add_theme_font_size_override("font_size", 18)
	status_label.add_theme_color_override("font_color", Color("#b9c5df"))
	add_child(status_label)


func _create_game_button(text: String, position: Vector2, color: Color, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.position = position
	button.size = Vector2(500, 72)
	button.add_theme_font_size_override("font_size", 24)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.pressed.connect(callback)

	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_left = 14
	style.corner_radius_bottom_right = 14
	button.add_theme_stylebox_override("normal", style)

	var hover_style := style.duplicate()
	hover_style.bg_color = color.lightened(0.12)
	button.add_theme_stylebox_override("hover", hover_style)
	add_child(button)


func _on_pong_pressed() -> void:
	get_tree().change_scene_to_file("res://pong.tscn")


func _on_red_ball_pressed() -> void:
	get_tree().change_scene_to_file("res://red_ball.tscn")


func _show_status(text: String) -> void:
	status_label.text = text
