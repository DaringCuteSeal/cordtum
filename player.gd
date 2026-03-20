extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_pressed("player_jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("player_left", "player_right")
	if direction != 0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_collide(Vector2(0, 1))
	move_and_slide()


# func _ready() -> void:
# 	$Sprite.play("walk")


func _process(delta: float) -> void:
	if velocity.x != 0:
		$Sprite.play("walk")
		$Sprite.flip_h = velocity.x < 0
	else:
		$Sprite.play("default")
