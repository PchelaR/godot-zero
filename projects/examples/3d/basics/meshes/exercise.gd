extends MeshInstance3D

@export var speed: float = 2.0

var material: StandardMaterial3D
var time: float = 0.0


func _ready() -> void:
	material = mesh.surface_get_material(0).duplicate() as StandardMaterial3D
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material_override = material


func _process(delta: float) -> void:
	time += delta
	material.albedo_color.a = 0.6 + 0.4 * sin(time * speed)
