extends Node

@export var effect: Node3D
@export var autoplay_time: float = 2.5
@export var area: float = 5.0

var clicked: bool = false
var timer: float = 0.5


func _process(delta: float) -> void:
	if clicked:
		return
	timer -= delta
	if timer <= 0.0:
		timer = autoplay_time
		var point: Vector3 = Vector3(randf_range(-area, area), 0.0, randf_range(-area, area) * 0.6)
		effect.call("play_at", point)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("build"):
		return
	var camera: Camera3D = get_viewport().get_camera_3d()
	var mouse: Vector2 = get_viewport().get_mouse_position()
	var origin: Vector3 = camera.project_ray_origin(mouse)
	var hit: Variant = Plane(Vector3.UP, 0.0).intersects_ray(origin, camera.project_ray_normal(mouse))
	if hit != null:
		clicked = true
		effect.call("play_at", hit)
