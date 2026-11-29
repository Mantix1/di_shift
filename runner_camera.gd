extends Camera2D


@onready var player: Node2D = get_parent() as Node2D

var follow_offset: Vector2
var fixed_y: float

func _ready() -> void:
	follow_offset = position
	fixed_y = global_position.y
	top_level = true
	global_position = player.global_position + follow_offset
	reset_smoothing()

func _process(delta: float) -> void:
	global_position = Vector2(player.global_position.x + follow_offset.x, fixed_y)
