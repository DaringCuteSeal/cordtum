extends Node2D


func gameplay_init():
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	gameplay_init()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
