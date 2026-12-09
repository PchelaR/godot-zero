extends Node3D

@export var speed: float = 4.0
@export var turn_speed: float = 1.0


func _process(delta: float) -> void:
	rotate_y(turn_speed * delta)
	position += -global_basis.z * speed * delta
