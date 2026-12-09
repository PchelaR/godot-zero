class_name StaminaWheel
extends Control

@export var stamina: Stamina
@export var target: Node3D
@export var radius: float = 20.0
@export var width: float = 7.0
@export var offset: Vector2 = Vector2(50.0, -50.0)
@export var fill_color: Color = Color("#7cc35a")
@export var tired_color: Color = Color("#e8552f")
@export var back_color: Color = Color(0.17, 0.13, 0.11, 0.35)


func _process(_delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return
	visible = stamina.current < stamina.maximum and not camera.is_position_behind(target.global_position)
	if visible:
		position = camera.unproject_position(target.global_position) + offset
		queue_redraw()


func _draw() -> void:
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, back_color, width, true)
	var share: float = stamina.current / stamina.maximum
	var color: Color = tired_color if stamina.exhausted else fill_color
	if share > 0.0:
		draw_arc(Vector2.ZERO, radius, -PI / 2.0, -PI / 2.0 + TAU * share, 48, color, width, true)
