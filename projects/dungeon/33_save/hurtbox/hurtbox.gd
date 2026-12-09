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
	var toward: Vector3 = (from - global_position).normalized()
	if guard and guard.try_block(from):
		get_tree().call_group("impact", "blocked", global_position + toward * 0.6)
		return true
	if health:
		health.damage(damage)
	hit.emit(from)
	var where: Vector3 = global_position + toward * 0.4 + Vector3.UP * 0.2
	get_tree().call_group("impact", "hit", where, owner.is_in_group("hero"))
	return true


func make_invulnerable(time: float) -> void:
	invulnerable = maxf(invulnerable, time)
