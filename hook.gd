extends Area2D

@export var HookString: Node
@export var Aim: Node
@export var Player: CharacterBody2D
@export var Tilemap: Node
@export var speed: int = 1600
@export var max_angle: float = PI * 4 / 3
@export var swing_speed: float = 20
@export var player_movements_swing_speed: float = 50
@export var swing_restitution_coefficient: float = 0.75

signal activate_able_hook  #able to hook
signal activate_able_unhook  #able to un-hook
signal start_swing
signal stop_swing

enum State { HIDDEN, HOOKED, HOOKING, UNHOOKING }
var state: State
var direction: Vector2
var aim_target_pos: Vector2

# for physics
var string_length: float
var swing_vx: float  # velocity when swinging


func update_hook_string_state(delta: float):
	HookString.set_point_position(0, Player.position)
	HookString.set_point_position(1, position)
	var x_dist = abs(Player.position.x - position.x)

	if (
		Input.is_action_pressed("player_left")
		and Player.position.x > position.x - string_length + 10
	):
		Player.velocity = (position - Player.position).normalized().rotated(-PI / 2) * swing_speed
	elif (
		Input.is_action_pressed("player_right")
		and Player.position.x < position.x + string_length - 10
	):
		Player.velocity = (position - Player.position).normalized().rotated(PI / 2) * swing_speed
	else:
		Player.velocity = Vector2.ZERO

	if (
		Player.position.y >= position.y
		and Player.position.y >= position.y + sqrt(string_length * string_length - x_dist * x_dist)
	):
		Player.position.y = position.y + sqrt(string_length * string_length - x_dist * x_dist)
	else:
		Player.velocity.y += get_gravity() * delta

	Player.move_and_slide()


func _on_aim_player_aim(pos: Vector2) -> void:
	aim_target_pos = pos
	state = State.HOOKING
	direction = (aim_target_pos - Player.position).normalized()
	position = Player.position
	Player.velocity.y = 0

	# update first before showing otherwise the previous position will be shown before _process is called
	update_hook_string_state(0)

	show()
	HookString.show()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	state = State.HIDDEN
	direction = Vector2.ZERO
	string_length = 0


func disable_hook():
	state = State.HIDDEN
	hide()
	HookString.hide()


# to be executed when swinging
func _physics_process(delta: float) -> void:
	pass


func process_hooking(delta: float):
	position += direction * speed * delta
	string_length = (position - Player.position).length()


func process_unhooking(delta: float):
	# the player might move so we have to recalculate the direction
	var curr_direction = (position - Player.position).normalized()
	position -= curr_direction * speed * delta

	# when the string gets short enough, disable the hooking
	var curr_string_length = (position - Player.position).length()
	if curr_string_length < 30 && string_length > 0:
		activate_able_hook.emit()
		disable_hook()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	match state:
		State.HOOKED:
			update_hook_string_state(delta)
		State.HOOKING:
			process_hooking(delta)
			update_hook_string_state(delta)
		State.UNHOOKING:
			process_unhooking(delta)
			update_hook_string_state(delta)
		_:
			pass


func _on_aim_player_aim_stop() -> void:
	state = State.UNHOOKING
	stop_swing.emit()


# When we hit something
func _on_body_entered(body: Node2D) -> void:
	if body == Tilemap and state == State.HOOKING:  # we dont care about physics when the hook is being unwinded
		state = State.HOOKED
		activate_able_unhook.emit()
		start_swing.emit()
