extends ColorRect

const TARGET_PACE = 700.0
const RECOVERY_PACE = 300.0
const HEAD_START_SECONDS = 5.0
const RECOVERY_SECONDS = 3.0

const FALLBACK_SPEED = 280.0
const CRASH_SURGE_SPEED = 380.0
const MAX_CLOSING_SPEED = 220.0
const CRASH_WARNING_GAP = 90.0
const SAFE_GAP_DURING_RECOVERY = 24.0

const PRESSURE_DISTANCE = 240.0
const MUSIC_DUCK_DB = 6.0
const FAR_SHAKE_PX = 5.0
const NEAR_SHAKE_PX = 18.0

@onready var player: CharacterBody2D = $"../Player"
@onready var camera: Camera2D = $"../Player/Camera2D"
@onready var boar_sprite: AnimatedSprite2D = $BoarSprite
@onready var chase_sound: AudioStreamPlayer2D = $ChaseSound
@onready var music: AudioStreamPlayer = $"../BackgroundMusic"
@onready var footstep_sound := get_node_or_null("FootstepSound") as AudioStreamPlayer
@onready var death_sequence = $"../DeathSequence"

var head_start_left := HEAD_START_SECONDS
var recovery_left := 0.0
var gap := 0.0
var step_time_left := 0.0
var shake_time := 0.0
var shake_strength := 0.0
var base_camera_offset := Vector2.ZERO
var base_music_db := 0.0
var base_huff_db := 0.0
var was_on_wall := false
var is_chasing := false


func _ready() -> void:
	base_camera_offset = camera.offset
	base_music_db = music.volume_db
	base_huff_db = chase_sound.volume_db
	boar_sprite.play("idle")
	set_physics_process(false)
	player.connect("run_started", _on_run_started)


func _on_run_started() -> void:
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	var offscreen_gap := get_offscreen_gap()

	if not is_chasing:
		head_start_left = maxf(0.0, head_start_left - delta)
		if head_start_left > 0.0:
			return

		is_chasing = true
		gap = offscreen_gap
		boar_sprite.play("run")
		chase_sound.play()

	var on_wall := player.is_on_wall()
	if on_wall and not was_on_wall and recovery_left <= 0.0:
		recovery_left = RECOVERY_SECONDS
		step_time_left = 0.0
	was_on_wall = on_wall

	var player_speed := maxf(0.0, player.get_real_velocity().x)
	var in_recovery := recovery_left > 0.0
	recovery_left = maxf(0.0, recovery_left - delta)

	var recovering_speed := in_recovery and player_speed >= RECOVERY_PACE

	if player_speed >= TARGET_PACE or recovering_speed:
		gap = move_toward(gap, offscreen_gap, FALLBACK_SPEED * delta)
	elif in_recovery and gap > CRASH_WARNING_GAP:
		gap = move_toward(gap, CRASH_WARNING_GAP, CRASH_SURGE_SPEED * delta)
	else:
		var closing_speed := clampf(TARGET_PACE - player_speed, 0.0, MAX_CLOSING_SPEED)
		gap -= closing_speed * delta

	if in_recovery:
		gap = maxf(gap, SAFE_GAP_DURING_RECOVERY)

	position.x = player.position.x - maxf(gap, 0.0) - size.x

	if gap <= 0.0:
		camera.offset = base_camera_offset
		music.volume_db = base_music_db
		death_sequence.die()
		return

	update_chase_feedback(delta, offscreen_gap)


func get_offscreen_gap() -> float:
	var viewport := get_viewport_rect()
	var player_screen_x := player.get_global_transform_with_canvas().origin.x
	var distance_to_left := (player_screen_x - viewport.position.x) / camera.zoom.x
	return maxf(240.0, distance_to_left + 96.0)


func update_chase_feedback(delta: float, offscreen_gap: float) -> void:
	var boar_on_screen := get_viewport_rect().has_point(
		boar_sprite.get_global_transform_with_canvas().origin
	)
	var closeness := 1.0 - clampf(gap / PRESSURE_DISTANCE, 0.0, 1.0)

	var music_target := base_music_db - MUSIC_DUCK_DB if boar_on_screen else base_music_db
	var huff_target := base_huff_db
	var shake_target := 0.0

	if boar_on_screen:
		huff_target += lerpf(3.0, 6.0, closeness)
		shake_target = lerpf(FAR_SHAKE_PX, NEAR_SHAKE_PX, closeness)

	music.volume_db = move_toward(music.volume_db, music_target, 18.0 * delta)
	chase_sound.volume_db = move_toward(
		chase_sound.volume_db, huff_target, 18.0 * delta
	)

	shake_strength = lerpf(shake_strength, shake_target, 1.0 - exp(-10.0 * delta))
	shake_time += delta
	var horizontal := sin(TAU * 7.0 * shake_time) * 0.65
	horizontal += sin(TAU * 13.0 * shake_time) * 0.35
	var vertical := sin(TAU * 9.0 * shake_time) * 0.7
	vertical += sin(TAU * 16.0 * shake_time) * 0.3
	camera.offset = base_camera_offset + Vector2(
		horizontal, vertical
	) * shake_strength / camera.zoom

	var closing_in := gap < offscreen_gap - 24.0
	if not closing_in:
		step_time_left = 0.0
		return

	step_time_left -= delta
	if step_time_left > 0.0:
		return

	if footstep_sound != null:
		footstep_sound.play()
	elif not chase_sound.playing:
		chase_sound.play()

	step_time_left = lerpf(0.85, 0.30, closeness)
