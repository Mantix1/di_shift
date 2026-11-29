extends CharacterBody2D

signal run_started

const TEST_RUN = false
const START_SPEED = 220.0
const BOOST_PER_TAP = 40.0
const MAX_SPEED = 1200.0
const DECELERATION = 80.0
const GRAVITY = 980.0

const NORMAL_BACKGROUND = Color("#FFD89A")
const SHADOW_BACKGROUND = Color("#24143D")

var current_speed = 0.0
var has_started = false
var in_second_dimension = false

@onready var player_sprite: AnimatedSprite2D = $PlayerSprite


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	floor_snap_length = 12.0
	apply_dimension()


func _physics_process(delta: float) -> void:
	var boost_pressed = Input.is_action_just_pressed("boost")

	if not has_started:
		if not boost_pressed:
			return
		has_started = true
		current_speed = START_SPEED
		run_started.emit()
	else:
		current_speed = move_toward(current_speed, 0.0, DECELERATION * delta)
		if boost_pressed:
			current_speed = minf(current_speed + BOOST_PER_TAP, MAX_SPEED)

	if Input.is_action_just_pressed("switch_dimension"):
		in_second_dimension = not in_second_dimension
		apply_dimension()

	velocity.x = current_speed

	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y = maxf(velocity.y, 0.0) + GRAVITY * delta

	move_and_slide()

	if is_on_wall():
		current_speed = 0.0

	if current_speed > 0.0:
		player_sprite.play("run")
		player_sprite.speed_scale = clampf(current_speed / START_SPEED, 0.35, 2.5)
	else:
		player_sprite.play("idle")
		player_sprite.speed_scale = 1.0


func apply_dimension() -> void:
	$"../NormalObstacles".visible = not in_second_dimension
	$"../ShadowObstacles".visible = in_second_dimension

	set_collision_mask_value(2, not in_second_dimension)
	set_collision_mask_value(3, in_second_dimension)

	$PlayerPlaceholder.color = Color.WHITE if in_second_dimension else Color("#282018")
	var background = SHADOW_BACKGROUND if in_second_dimension else NORMAL_BACKGROUND
	RenderingServer.set_default_clear_color(background)
	$"../ForestBackground/ForestTint".color = Color("#B89AFF") if in_second_dimension else Color("#FFE0AE")

	if TEST_RUN:
		$"../NormalObstacles".hide()
		$"../ShadowObstacles".hide()
		set_collision_mask_value(2, false)
		set_collision_mask_value(3, false)
		$"../Chaser".hide()
		$"../Chaser".process_mode = Node.PROCESS_MODE_DISABLED
