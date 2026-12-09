extends Node


func _ready() -> void:
	print(Vector3.ZERO)
	print(Vector3.UP)
	print(Vector3.RIGHT)
	print(Vector3.FORWARD)
	print(Vector3.BACK)
	print(Vector3(3, 0, 4).length())
	print(Vector3(0, 3, 4).normalized())
	print(Vector3(1, 2, 3) + Vector3(1, 0, 0))
	print(Vector3(1, 0, 0).distance_to(Vector3(1, 3, 4)))
