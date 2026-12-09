extends Node3D

@export var crate_scene: PackedScene
@export var drop_height: float = 6.0
@export var area_size: float = 6.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		var crate: RigidBody3D = crate_scene.instantiate()
		crate.position = Vector3(randf_range(-area_size, area_size), drop_height, randf_range(-area_size, area_size))
		crate.rotation = Vector3(randf(), randf(), randf())
		add_child(crate)
