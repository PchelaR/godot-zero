extends Node3D

@export var ray_length: float = 100.0

@onready var camera: Camera3D = $Camera
@onready var marker: Node3D = $Marker


func _unhandled_input(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	var from: Vector3 = camera.project_ray_origin(click.position)
	var to: Vector3 = from + camera.project_ray_normal(click.position) * ray_length
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit:
		marker.global_position = hit["position"]
		marker.show()
