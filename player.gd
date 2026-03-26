extends CharacterBody2D

@export var SPEED: float
@export var JUMP_VELOCITY: float

enum State { NORMAL, SWING }
var curr_state: State


# velocity etc are set in hook.gd
func process_swing(delta: float) -> void:
	pass


func process_normal(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_pressed("player_jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("player_left", "player_right")
	if direction != 0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_collide(Vector2(0, 1))  #bru what does this do?
	move_and_slide()


func _physics_process(delta: float) -> void:
	match curr_state:
		State.NORMAL:
			process_normal(delta)
		State.SWING:
			process_swing(delta)


func _ready() -> void:
	curr_state = State.NORMAL


func _process(delta: float) -> void:
	print("curr state: ", curr_state)
	match curr_state:
		State.NORMAL:
			if velocity.x != 0:
				$Sprite.play("walk")
				$Sprite.flip_h = velocity.x < 0
			else:
				$Sprite.play("default")
		State.SWING:
			$Sprite.play("swing")
			if Input.is_action_just_pressed("player_left"):
				$Sprite.flip_h = true
			elif Input.is_action_just_pressed("player_right"):
				$Sprite.flip_h = false


func _on_hook_start_swing() -> void:
	curr_state = State.SWING


func _on_hook_stop_swing() -> void:
	curr_state = State.NORMAL
