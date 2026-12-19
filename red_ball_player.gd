extends CharacterBody2D


const SPEED := 260.0
const JUMP_SPEED := 620.0

var gravity := 1450.0
var previous_bottom := 0.0


func _ready() -> void:
	previous_bottom = global_position.y + 18.0


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = min(velocity.y, 0.0)

	var direction := 0.0
	if Input.is_physical_key_pressed(KEY_A):
		direction -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		direction += 1.0
	velocity.x = direction * SPEED

	if Input.is_physical_key_pressed(KEY_SPACE) and is_on_floor():
		velocity.y = -JUMP_SPEED

	previous_bottom = global_position.y + 18.0
	move_and_slide()
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 18, Color("#ff4f64"))
	draw_circle(Vector2(-5, -5), 4, Color("#ffd5dc"))
