class_name HeartIcon
extends Control

@export var full_color: Color = Color("#e8552f")
@export var empty_color: Color = Color("#7d6a5a")

var full: bool = true:
	set(value):
		full = value
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(30, 28)
	pivot_offset = custom_minimum_size / 2.0


func _draw() -> void:
	draw_colored_polygon(_shape(), full_color if full else empty_color)


func pop(hurt: bool) -> void:
	scale = Vector2.ONE * 1.5
	modulate = Color(2, 2, 2) if hurt else Color.WHITE
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate", Color.WHITE, 0.3)


func _shape() -> PackedVector2Array:
	var points: PackedVector2Array = []
	var center: Vector2 = size / 2.0
	var unit: float = minf(size.x, size.y) / 36.0
	for index: int in 32:
		var t: float = TAU * index / 32.0
		var x: float = 16.0 * pow(sin(t), 3.0)
		var y: float = 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)
		points.append(center + Vector2(x, -y - 2.5) * unit)
	return points
