extends MultiMeshInstance3D

@export var count: int = 30000
@export var area: Vector2 = Vector2(40.0, 40.0)


func _ready() -> void:
	multimesh.instance_count = count
	for index: int in count:
		var shape := Basis.from_scale(Vector3(randf_range(0.8, 1.3), randf_range(0.6, 1.4), 1.0))
		shape = Basis(Vector3.UP, randf() * TAU) * shape
		var tilt_axis := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized()
		shape = Basis(tilt_axis, randf_range(0.0, 0.4)) * shape
		var spot := Vector3(randf_range(-0.5, 0.5) * area.x, 0.0, randf_range(-0.5, 0.5) * area.y)
		multimesh.set_instance_transform(index, Transform3D(shape, spot))
		var shade: float = randf_range(0.8, 1.15)
		multimesh.set_instance_color(index, Color(shade, shade * randf_range(0.95, 1.08), shade))
