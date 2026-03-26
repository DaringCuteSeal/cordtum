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
func swinging_physics_process(delta: float) -> void:
	var x_dist = abs(Player.position.x - position.x)

	if Player.is_on_ceiling():
		if Input.is_action_pressed("player_left") and Player.position.x > position.x:
			Player.velocity += (
				(position - Player.position).normalized().rotated(-PI / 2) * swing_speed
			)
		elif Input.is_action_pressed("player_right") and Player.position.x < position.x:
			Player.velocity += (
				(position - Player.position).normalized().rotated(PI / 2) * swing_speed
			)
	else:
		if (
			Input.is_action_pressed("player_left")
			and Player.position.x > position.x - string_length + 2
		):
			Player.velocity = (
				(position - Player.position).normalized().rotated(-PI / 2) * swing_speed * 40
			)
		elif (
			Input.is_action_pressed("player_right")
			and Player.position.x < position.x + string_length - 2
		):
			Player.velocity = (
				(position - Player.position).normalized().rotated(PI / 2) * swing_speed * 40
			)
		else:
			Player.velocity.x = 0

	var target_dy = sqrt(string_length * string_length - x_dist * x_dist)
	if is_nan(target_dy):
		target_dy = 0
	if Player.position.y >= position.y and (Player.position.y >= position.y + target_dy):
		Player.position.y = lerp(Player.position.y, position.y + target_dy, 0.1)
	else:
		Player.velocity.y += Player.get_gravity().y * delta

	# Restoring force
	Player.velocity.x += (position.x - Player.position.x) * delta * 200
	Player.move_and_slide()


func _physics_process(delta: float) -> void:
	if state == State.HOOKED:
		swinging_physics_process(delta)


func process_hooking(delta: float):
	position += direction * speed * delta
	string_length = (position - Player.position).length()


func process_unhooking(delta: float):
	# the player might move so we have to recalculate the direction
	var curr_direction = (position - Player.position).normalized()
	position -= curr_direction * speed * delta

	# when the string gets short enough, disable the hooking
	var curr_string_length = (position - Player.position).length()
	if curr_string_length < 30 && string_length >= 0:
		activate_able_hook.emit()
		disable_hook()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	match state:
		State.HOOKED:
			update_hook_string_state(delta)
			if (
				Input.is_action_pressed("player_hook_shorten")
				and not Player.position.y - 30 <= position.y
				and not Player.is_on_ceiling()
			):
				string_length = move_toward(string_length, 0, 300 * delta)
			elif Input.is_action_pressed("player_hook_elongate") and not Player.is_on_floor():
				var x_dist = abs(Player.position.x - position.x)
				var target_dy = sqrt(string_length * string_length - x_dist * x_dist)
				if is_nan(target_dy):
					target_dy = 0
				var target_y = position.y + target_dy
				Player.position.y = lerp(Player.position.y, target_y, 0.1)
				string_length += 300 * delta
		State.HOOKING:
			process_hooking(delta)
			update_hook_string_state(delta)
		State.UNHOOKING:
			swinging_physics_process(delta)
			process_unhooking(delta)
			update_hook_string_state(delta)


func _on_aim_player_aim_stop() -> void:
	Player.velocity.y = 0.0
	state = State.UNHOOKING
	stop_swing.emit()


# When we hit something
func _on_body_entered(body: Node2D) -> void:
	if body == Tilemap and state == State.HOOKING:  # we dont care about physics when the hook is being unwinded
		state = State.HOOKED
		activate_able_unhook.emit()
		start_swing.emit()
