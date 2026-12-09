class_name Dissolve
extends RefCounted


static func start(model: Node3D, material: ShaderMaterial, delay: float, time: float) -> void:
	var dissolve: ShaderMaterial = material.duplicate()
	for mesh: Node in model.find_children("*", "MeshInstance3D"):
		(mesh as MeshInstance3D).material_override = dissolve
	var tween: Tween = model.create_tween()
	tween.tween_property(dissolve, "shader_parameter/progress", 1.0, time).set_delay(delay)
