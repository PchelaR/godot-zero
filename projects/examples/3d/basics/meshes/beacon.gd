extends MeshInstance3D

@export var interval: float = 0.5

var material: StandardMaterial3D
var timer: float = 0.0


func _ready() -> void:
	material = mesh.surface_get_material(0).duplicate() as StandardMaterial3D
	material_override = material


func _process(delta: float) -> void:
	timer += delta
	if timer >= interval:
		timer -= interval
		material.emission_enabled = not material.emission_enabled
