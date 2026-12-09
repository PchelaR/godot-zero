class_name Enemy
extends CharacterBody3D

@export var speed: float = 1.5
@export var knockback: float = 9.0
@export var friction: float = 30.0

var wander: Vector3 = Vector3.ZERO
var wander_timer: float = 0.0
var push: Vector3 = Vector3.ZERO

@onready var model: Node3D = $Model


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	wander_timer -= delta
	if wander_timer <= 0.0 or is_on_wall():
		wander_timer = randf_range(1.5, 3.0)
		wander = Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	push = push.move_toward(Vector3.ZERO, friction * delta)
	var move: Vector3 = wander * speed + push
	velocity.x = move.x
	velocity.z = move.z
	move_and_slide()


func _on_hurtbox_hit(from: Vector3) -> void:
	var away: Vector3 = global_position - from
	push = Vector3(away.x, 0.0, away.z).normalized() * knockback
	model.scale = Vector3.ONE * 1.3
	create_tween().tween_property(model, "scale", Vector3.ONE, 0.15)


func _on_health_died() -> void:
	queue_free()
