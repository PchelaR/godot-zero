class_name Grass
extends Node3D

@export var plateau: GridMap
@export var blade: Mesh
@export var patches: FastNoiseLite
@export_range(-1.0, 1.0) var threshold: float = 0.0
@export var density: float = 30.0
@export var floor_item: int = 0
@export var chunk_size: float = 8.0
@export var view_distance: float = 40.0


func _ready() -> void:
	add_to_group("grass")
	var chunks: Dictionary = {}
	var cell: Vector3 = plateau.cell_size
	var per_cell: int = roundi(density * cell.x * cell.z)
	for top: Vector3 in _ground_tops():
		for index: int in per_cell:
			var spot: Vector3 = top + Vector3(randf_range(-0.5, 0.5) * cell.x, 0.0, randf_range(-0.5, 0.5) * cell.z)
			if not covers(spot):
				continue
			var key := Vector2i(floori(spot.x / chunk_size), floori(spot.z / chunk_size))
			if not chunks.has(key):
				chunks[key] = []
			chunks[key].append(spot)
	for key: Vector2i in chunks:
		_add_chunk(chunks[key])


func covers(point: Vector3) -> bool:
	return patches.get_noise_2d(point.x, point.z) > threshold


func _add_chunk(spots: Array) -> void:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = blade
	multimesh.instance_count = spots.size()
	for index: int in spots.size():
		var shape := Basis.from_scale(Vector3(randf_range(0.8, 1.3), randf_range(0.7, 1.4), 1.0))
		shape = Basis(Vector3.UP, randf() * TAU) * shape
		var tilt_axis := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized()
		shape = Basis(tilt_axis, randf_range(0.0, 0.4)) * shape
		multimesh.set_instance_transform(index, Transform3D(shape, spots[index] - global_position))
		var shade: float = randf_range(0.8, 1.15)
		multimesh.set_instance_color(index, Color(shade, shade * randf_range(0.95, 1.08), shade))
	var chunk := MultiMeshInstance3D.new()
	chunk.multimesh = multimesh
	chunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chunk.visibility_range_end = view_distance
	add_child(chunk)


func _ground_tops() -> Array[Vector3]:
	var highest: Dictionary = {}
	for cell: Vector3i in plateau.get_used_cells():
		var column := Vector2i(cell.x, cell.z)
		if not highest.has(column) or cell.y > highest[column].y:
			highest[column] = cell
	var tops: Array[Vector3] = []
	for column: Vector2i in highest:
		var cell: Vector3i = highest[column]
		if plateau.get_cell_item(cell) == floor_item:
			var top: Vector3 = plateau.map_to_local(cell) + Vector3.UP * plateau.cell_size.y / 2.0
			tops.append(plateau.to_global(top))
	return tops
