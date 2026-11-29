extends CanvasLayer

const RESTART_DELAY_SECONDS = 4.0

@onready var player_sprite: AnimatedSprite2D = $"../Player/PlayerSprite"
@onready var death_sound: AudioStreamPlayer = $DeathSound
@onready var retry_label: Label = $RetryLabel

var dying := false
var can_restart := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	retry_label.text = "Tap Left Shift to retry"
	retry_label.hide()


func die() -> void:
	if dying:
		return

	dying = true
	get_tree().paused = true

	# Keep the death animation running while gameplay is paused.
	player_sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	player_sprite.speed_scale = 1.0
	player_sprite.play("dead")
	death_sound.play()

	await get_tree().create_timer(RESTART_DELAY_SECONDS, true).timeout
	can_restart = true
	retry_label.show()


func _input(event: InputEvent) -> void:
	if not dying or not event.is_action_pressed("boost"):
		return

	get_viewport().set_input_as_handled()
	if can_restart:
		get_tree().paused = false
		get_tree().reload_current_scene()
		
