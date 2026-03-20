extends Camera2D

@export var player: Node
var window_height: int
var window_width: int


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position = player.position
	# player.position, get_viewport().get_visible_rect().get_center(), Vector2(2560, 2048)
	# )
