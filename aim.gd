extends AnimatedSprite2D

signal player_aim(pos: Vector2)
signal player_aim_stop

enum State { ACTIVE, HOOKED }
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
		if curr_state == State.ACTIVE:  # switch to hooked
			play("cursor")
			player_aim.emit(aim_pos)
			curr_state = State.HOOKED
		elif curr_state == State.HOOKED:  # switch to active
			play("aim")
			player_aim_stop.emit()
			curr_state = State.ACTIVE
