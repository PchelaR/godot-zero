class_name Guard
extends Node

signal blocked(from: Vector3)

@export var facing: Node3D
@export_range(0.0, 180.0) var angle: float = 120.0

var active: bool = false


func try_block(from: Vector3) -> bool:
	if not active:
		return false
	var to_attacker: Vector3 = from - facing.global_position
	to_attacker.y = 0.0
	var forward: Vector3 = -facing.global_basis.z
	forward.y = 0.0
	if forward.angle_to(to_attacker) > deg_to_rad(angle) / 2.0:
		return false
	blocked.emit(from)
	return true
