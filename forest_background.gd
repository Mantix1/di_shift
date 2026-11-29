extends CanvasLayer

const SCROLL_FACTOR = 0.3

@onready var player: Node2D = $"../Player"
@onready var bushes: TextureRect = $NearBush
@onready var treetops: TextureRect = $NearTreetops

var scroll_material = ShaderMaterial.new()
var start_x: float

func _ready() -> void:
	start_x = player.global_position.x

	var shader = Shader.new()
	shader.code = """
		shader_type canvas_item;
		uniform float shift = 0.0;

		void vertex() {
			UV.x += shift;
		}
	"""
	scroll_material.shader = shader

	for layer in [bushes, treetops]:
		layer.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		layer.material = scroll_material

func _process(_delta: float) -> void:
	var distance = player.global_position.x - start_x
	var shift = distance * SCROLL_FACTOR / maxf(bushes.size.x, 1.0)
	scroll_material.set_shader_parameter("shift", fposmod(shift, 1.0))
