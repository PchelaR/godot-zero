extends Node3D

@export var orbit_speed: float = 1.0
@export var spin_speed: float = 3.0

@onready var cube: MeshInstance3D = $Cube


func _process(delta: float) -> void:
	rotate_y(orbit_speed * delta)
	cube.rotate_x(spin_speed * delta)
