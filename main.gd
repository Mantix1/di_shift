extends Node2D

@onready var normal_wall: Node2D = $NormalObstacles/TestWall
@onready var shadow_wall: Node2D = $ShadowObstacles/ShadowWall
@onready var spikes: Node2D = $NormalObstacles/SpikeStrip

func _ready() -> void:
	for section in range(10):
		var start_x = 2600 + section * 2100

		place_copy(normal_wall, start_x)
		place_copy(shadow_wall, start_x + 500)

		if section % 2 == 0:
			place_copy(spikes, start_x + 1050)
			place_copy(shadow_wall, start_x + 1650)
		else:
			place_copy(normal_wall, start_x + 950)
			place_copy(spikes, start_x + 1500)

func place_copy(original: Node2D, world_x: float) -> void:
	var copy := original.duplicate() as Node2D
	original.get_parent().add_child(copy)
	copy.global_position.x = world_x
