class_name Shield
extends Node3D

@onready var board: Node3D = $Board


func raise(on: bool) -> void:
	board.position = Vector3(0.0, 0.0, -0.55) if on else Vector3(-0.5, 0.0, 0.0)
	board.rotation.y = 0.0 if on else PI / 2.0
