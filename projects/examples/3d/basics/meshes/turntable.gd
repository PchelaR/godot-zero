extends Node3D

@export var speed: float = 0.8


func _process(delta: float) -> void:
	for child: Node3D in get_children():
		child.rotate_y(speed * delta)
