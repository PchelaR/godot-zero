extends Node3D

@export var target: Node3D
@export var smoothing: float = 6.0


func _physics_process(delta: float) -> void:
	global_position = global_position.lerp(target.global_position, 1.0 - exp(-smoothing * delta))
