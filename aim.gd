extends AnimatedSprite2D

signal player_aim(pos: Vector2)
signal player_aim_stop

enum State { ACTIVE, ACTIVE_HOOKED, DISABLED }
var aim_pos: Vector2
var curr_state: State


func get_aim_pos() -> Vector2:
	return aim_pos


func render():
	position = aim_pos


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play("aim")
	curr_state = State.ACTIVE


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	aim_pos = get_global_mouse_position()
	render()

	if Input.is_action_just_pressed("player_hook"):
		if curr_state == State.ACTIVE:
			player_aim.emit(aim_pos)
			curr_state = State.ACTIVE_HOOKED
		elif curr_state == State.ACTIVE_HOOKED:  # if hooked, disable after aiming
			player_aim_stop.emit()
			curr_state = State.DISABLED

	match curr_state:
		State.ACTIVE:
			play("aim")
		State.ACTIVE_HOOKED:
			play("cursor")
		State.DISABLED:
			play("cursor")


func _on_hook_activate_able_hook() -> void:
	curr_state = State.ACTIVE


func _on_hook_activate_able_unhook() -> void:
	curr_state = State.ACTIVE_HOOKED
