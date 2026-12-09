class_name LockOn
extends Node3D

signal changed(target: Node3D)

@export var max_distance: float = 14.0
@export var marker: Node3D

var target: Node3D = null
var bob: float = 0.0


func _process(delta: float) -> void:
	if target != null and (not is_instance_valid(target) or _too_far(target)):
		_set_target(null)
	var shown: Node3D = target if target else _find()
	marker.visible = shown != null
	if shown:
		bob += delta
		var height: float = 1.6 + sin(bob * 6.0) * 0.08
		marker.global_position = shown.global_position + Vector3.UP * height
		marker.scale = Vector3.ONE * (1.0 if target else 0.6)


func toggle() -> void:
	_set_target(null if target else _find())


func _find() -> Node3D:
	var best: Node3D = null
	var best_distance: float = max_distance
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var enemy: Node3D = node as Node3D
		var distance: float = global_position.distance_to(enemy.global_position)
		if distance < best_distance:
			best = enemy
			best_distance = distance
	return best


func _too_far(node: Node3D) -> bool:
	return global_position.distance_to(node.global_position) > max_distance * 1.5


func _set_target(new_target: Node3D) -> void:
	target = new_target
	changed.emit(target)
