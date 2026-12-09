class_name Crosshair
extends Control

@export var bow: Bow
@export var color: Color = Color("#2b211c")
@export var ready_color: Color = Color("#e8552f")
@export var marker_time: float = 0.3

var marker: float = 0.0


func _ready() -> void:
	bow.hit.connect(_on_bow_hit)


func _process(delta: float) -> void:
	marker = maxf(marker - delta / Engine.time_scale, 0.0)
	visible = bow.aiming or marker > 0.0
	if visible:
		queue_redraw()


func _draw() -> void:
	var center: Vector2 = get_viewport_rect().size / 2.0
	if marker > 0.0:
		for corner: Vector2 in [Vector2(1, 1), Vector2(1, -1)]:
			draw_line(center - corner * 14.0, center + corner * 14.0, ready_color, 3.0)
	if not bow.aiming:
		return
	var progress: float = bow.draw_progress()
	var radius: float = lerpf(26.0, 10.0, progress)
	var tint: Color = ready_color if progress >= 1.0 else color
	draw_arc(center, radius, 0.0, TAU, 32, tint, 3.0, true)
	draw_circle(center, 2.5, tint)
	var font: Font = get_theme_default_font()
	var text: String = "Стрелы: %d" % bow.arrows
	var where: Vector2 = center + Vector2(28.0, 44.0)
	draw_string(font, where, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 20, color)


func _on_bow_hit() -> void:
	marker = marker_time
