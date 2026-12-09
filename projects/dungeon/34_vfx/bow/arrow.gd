class_name Arrow
extends Node3D

@export var speed: float = 55.0
@export var drop: float = 0.35
@export var streak_length: float = 4.0
@export var damage: int = 2
@export var life_time: float = 6.0
@export_flags_3d_physics var targets: int = 12

var velocity: Vector3 = Vector3.ZERO
var stuck: bool = false
var origin: Vector3 = Vector3.ZERO
var shooter: Bow = null
var travelled: float = 0.0
var ignored: Array[RID] = []
var world_gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var streak: MeshInstance3D = $Streak
@onready var pickup: Interactable = $Pickup


func launch(direction: Vector3) -> void:
	origin = global_position
	velocity = direction * speed
	_face(direction)


func _physics_process(delta: float) -> void:
	life_time -= delta
	if life_time <= 0.0:
		queue_free()
		return
	if stuck:
		return
	velocity += Vector3.DOWN * world_gravity * drop * delta
	var step: Vector3 = velocity * delta
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var target: Dictionary = _find_target(space, step)
	var wall: Dictionary = space.intersect_ray(
		PhysicsRayQueryParameters3D.create(global_position, global_position + step, 1)
	)
	if target and (wall.is_empty() or _closer(target, wall)):
		_hit(target.collider as Hurtbox, target.rid)
		return
	if wall:
		global_position = wall.position
		get_tree().call_group("impact", "dust", global_position)
		_stick()
		return
	global_position += step
	travelled += step.length()
	_face(velocity)
	var length: float = minf(travelled, streak_length)
	streak.scale.z = length
	streak.position.z = length / 2.0
	_whoosh()


func _find_target(space: PhysicsDirectSpaceState3D, step: Vector3) -> Dictionary:
	var excluded: Array[RID] = ignored.duplicate()
	var query := PhysicsRayQueryParameters3D.create(global_position, global_position + step, targets)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	for attempt: int in 4:
		query.exclude = excluded
		var found: Dictionary = space.intersect_ray(query)
		if found.is_empty() or found.collider is Hurtbox:
			return found
		excluded.append(found.rid)
	return {}


func _whoosh() -> void:
	if shooter == null:
		return
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var enemy: Enemy = node as Enemy
		if enemy:
			enemy.hear_arrow(global_position, origin)


func _closer(first: Dictionary, second: Dictionary) -> bool:
	var a: Vector3 = first.position
	var b: Vector3 = second.position
	return global_position.distance_to(a) < global_position.distance_to(b)


func _hit(hurtbox: Hurtbox, rid: RID) -> void:
	ignored.append(rid)
	var health_before: int = hurtbox.health.current if hurtbox.health else 0
	if not hurtbox.take_hit(damage, origin):
		return
	if hurtbox.health and hurtbox.health.current == health_before:
		velocity = Vector3.DOWN * 2.0 - velocity.normalized() * 3.0
		return
	if shooter:
		shooter.register_hit()
	queue_free()


func _stick() -> void:
	stuck = true
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(streak, "scale:z", 0.01, 0.15)
	tween.tween_property(streak, "position:z", 0.0, 0.15)
	life_time = 30.0
	pickup.set_deferred("monitorable", true)
	_whoosh()


func _on_pickup_used(hero: Hero) -> void:
	hero.bow.add_arrows(1)
	queue_free()


func _face(direction: Vector3) -> void:
	if absf(direction.normalized().y) < 0.99:
		look_at(global_position + direction)
