extends Node

@export var hit_scene: PackedScene
@export var sparks_scene: PackedScene
@export var dust_scene: PackedScene


func hit(where: Vector3, hero_hurt: bool) -> void:
	_burst(hit_scene, where)
	shake(0.5 if hero_hurt else 0.2)


func blocked(where: Vector3) -> void:
	_burst(sparks_scene, where)
	shake(0.15)


func shake(amount: float) -> void:
	get_tree().call_group("camera_rig", "shake", amount)


func _burst(scene: PackedScene, where: Vector3) -> void:
	var burst: CPUParticles3D = scene.instantiate()
	get_tree().current_scene.add_child(burst)
	burst.global_position = where
	burst.emitting = true


func dust(where: Vector3) -> void:
	_burst(dust_scene, where)
