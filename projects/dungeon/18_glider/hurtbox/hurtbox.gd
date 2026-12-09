class_name Hurtbox
extends Area3D

signal hit(from: Vector3)

@export var health: Health
@export var guard: Guard

var invulnerable: float = 0.0

@onready var cooldown: Timer = $Cooldown


func _physics_process(delta: float) -> void:
	invulnerable = maxf(invulnerable - delta, 0.0)


func take_hit(damage: int, from: Vector3) -> bool:
	if invulnerable > 0.0 or not cooldown.is_stopped():
		return false
	cooldown.start()
	if guard and guard.try_block(from):
		return true
	if health:
		health.damage(damage)
	hit.emit(from)
	return true


func make_invulnerable(time: float) -> void:
	invulnerable = maxf(invulnerable, time)
