extends Polygon2D

@onready var player: CharacterBody2D = $"../../Player"
@onready var hitbox: Area2D = $Hitbox
@onready var death_sequence = $"../../DeathSequence"


func _ready() -> void:
	color = Color("#873300")
	polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(16, -24), Vector2(32, 0),
		Vector2(48, -24), Vector2(64, 0),
		Vector2(80, -24), Vector2(96, 0)
	])


func _physics_process(_delta: float) -> void:
	if is_visible_in_tree() and hitbox.overlaps_body(player):
		death_sequence.die()
