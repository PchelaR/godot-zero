class_name Hurtbox
extends Area3D

signal hit(from: Vector3)

@export var health: Health
@export var guard: Guard

@onready var cooldown: Timer = $Cooldown


func take_hit(damage: int, from: Vector3) -> bool:
	if not cooldown.is_stopped():
		return false
	cooldown.start()
	if guard and guard.try_block(from):
		return true
	if health:
		health.damage(damage)
	hit.emit(from)
	return true
