extends Sprite2D

const SIZE: Vector2i = Vector2i(576, 284)

@export var color: Color = Color("#7d6a5a"):
	set(value):
		color = value
		self_modulate = value

var mask: Image = Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
var ground_texture: ImageTexture


func reset() -> void:
	self_modulate = color
	mask.fill(Color.TRANSPARENT)
	for x: int in SIZE.x:
		var t: float = float(x) / (SIZE.x - 1)
		var surface: int = roundi(222.0 - 101.0 * pow(sin(PI * t), 2.0) + 8.0 * sin(TAU * t * 2.0))
		mask.fill_rect(Rect2i(x, surface, 1, SIZE.y - surface), Color.WHITE)
	if ground_texture == null:
		ground_texture = ImageTexture.create_from_image(mask)
		texture = ground_texture
	else:
		ground_texture.update(mask)


func is_solid(point: Vector2) -> bool:
	var pixel: Vector2i = Vector2i(to_local(point).floor())
	return Rect2i(Vector2i.ZERO, SIZE).has_point(pixel) and mask.get_pixelv(pixel).a > 0.0


func carve(center: Vector2, radius: float) -> void:
	var local_center: Vector2 = to_local(center)
	var local_radius: float = radius / absf(global_scale.x)
	var extent: Vector2 = Vector2.ONE * local_radius
	var start: Vector2i = Vector2i((local_center - extent).floor())
	var end: Vector2i = Vector2i((local_center + extent).ceil())
	var area: Rect2i = Rect2i(start, end - start + Vector2i.ONE).intersection(Rect2i(Vector2i.ZERO, SIZE))
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			var pixel_center: Vector2 = Vector2(x, y) + Vector2(0.5, 0.5)
			if pixel_center.distance_squared_to(local_center) <= local_radius * local_radius:
				mask.set_pixel(x, y, Color.TRANSPARENT)
	ground_texture.update(mask)
