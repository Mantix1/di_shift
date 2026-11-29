extends Label

@onready var player: CharacterBody2D = $"../Player"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _physics_process(_delta: float) -> void:
	if get_tree().paused:
		if Input.is_action_just_pressed("boost"):
			get_tree().paused = false
			get_tree().reload_current_scene()
		return

	if player.position.x >= position.x:
		text = "YOU ESCAPED!\nTap Left Shift to play again"
		get_tree().paused = true
