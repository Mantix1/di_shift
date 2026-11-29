extends Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -180
	offset_right = -16
	offset_top = 16
	offset_bottom = 48
	horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

@onready var player: CharacterBody2D = $"../../Player"

func _process(_delta: float) -> void:
	var speed = roundi(absf(player.get_real_velocity().x))
	text = "Speed: %d px/s" % speed
