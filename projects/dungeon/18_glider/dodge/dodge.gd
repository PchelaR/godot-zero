class_name Dodge
extends Node

signal changed(charges: int)

@export var max_charges: int = 3
@export var recharge_time: float = 1.5
@export var speed: float = 14.0
@export var duration: float = 0.2
@export var hurtbox: Hurtbox

var charges: int = 0
var recharge: float = 0.0
var time_left: float = 0.0
var direction: Vector3 = Vector3.ZERO


func _ready() -> void:
	charges = max_charges


func _physics_process(delta: float) -> void:
	time_left = maxf(time_left - delta, 0.0)
	if charges < max_charges:
		recharge += delta
		if recharge >= recharge_time:
			recharge = 0.0
			charges += 1
			changed.emit(charges)


func start(new_direction: Vector3) -> bool:
	if charges == 0 or time_left > 0.0:
		return false
	charges -= 1
	direction = new_direction
	time_left = duration
	hurtbox.make_invulnerable(duration + 0.1)
	changed.emit(charges)
	return true


func is_dodging() -> bool:
	return time_left > 0.0


func velocity() -> Vector3:
	return direction * speed
