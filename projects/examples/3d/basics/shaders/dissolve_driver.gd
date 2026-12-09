extends MeshInstance3D

@export var speed: float = 0.4

var time: float = 0.0
var material: ShaderMaterial


func _ready() -> void:
	material = material_override as ShaderMaterial


func _process(delta: float) -> void:
	time += delta * speed
	material.set_shader_parameter("progress", pingpong(time, 1.0))
