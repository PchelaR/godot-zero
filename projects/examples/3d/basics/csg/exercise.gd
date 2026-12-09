extends CSGBox3D

@export var holes: int = 6
@export var hole_radius: float = 0.3


func _ready() -> void:
	for index: int in holes:
		var hole: CSGSphere3D = CSGSphere3D.new()
		hole.operation = CSGShape3D.OPERATION_SUBTRACTION
		hole.radius = hole_radius
		hole.position = Vector3(
			randf_range(-size.x, size.x) / 2.0, randf_range(-size.y, size.y) / 2.0, randf_range(-size.z, size.z) / 2.0
		)
		add_child(hole)
