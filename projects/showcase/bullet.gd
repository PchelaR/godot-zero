class_name Bullet
extends Node2D

signal hit(bullet: Bullet, collider: Object, point: Vector2)

@export var speed: float = 1400.0
@export var lifetime: float = 0.7

var direction: Vector2 = Vector2.RIGHT
var damage: float = 10.0
var by_player: bool = false
var collision_mask: int = 15
var exclude: Array[RID] = []


func launch(source: Vector2, muzzle: Vector2, toward: Vector2, ignore: Array[RID]) -> bool:
	direction = toward.normalized()
	rotation = direction.angle()
	exclude = ignore
	if _hit_between(source, muzzle):
		return false
	global_position = muzzle
	return true


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	var from: Vector2 = global_position
	var to: Vector2 = from + direction * speed * delta
	if not _hit_between(from, to):
		global_position = to


func _hit_between(from: Vector2, to: Vector2) -> bool:
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from, to, collision_mask, exclude)
	query.hit_from_inside = true
	var result: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return false
	hide()
	hit.emit(self, result["collider"], result["position"])
	queue_free()
	return true
