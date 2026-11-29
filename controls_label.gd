extends Label

const DISPLAY_SECONDS = 5.0

@onready var player: CharacterBody2D = $"../../Player"


func _ready() -> void:
	player.connect("run_started", _on_run_started, CONNECT_ONE_SHOT)


func _on_run_started() -> void:
	await get_tree().create_timer(DISPLAY_SECONDS).timeout
	hide()
