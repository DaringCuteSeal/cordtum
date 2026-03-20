extends Area2D

@export var HookString: Node
@export var Player: Node

enum State { HIDDEN, HOOKED }
var state: State


func update_hook_string_state():
	HookString.set_point_position(0, Player.position)
	HookString.set_point_position(1, position)


func _on_aim_player_aim(pos: Vector2) -> void:
	state = State.HOOKED
	position = pos

	# update first before showing otherwise the previous position will be shown before _process is called
	update_hook_string_state()

	show()
	HookString.show()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	state = State.HIDDEN


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if state == State.HOOKED:
		update_hook_string_state()


func _on_aim_player_aim_stop() -> void:
	state = State.HIDDEN
	hide()
	HookString.hide()
