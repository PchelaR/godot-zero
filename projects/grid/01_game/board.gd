extends Node3D

const State = preload("res://grid_state.gd")
const CELL: float = 1.12
const WIRE_Y: float = 0.09

var state: State
var tiles: Node3D
var equipment: Node3D
var preview: Node3D
var hover_frame: MeshInstance3D
var tile_light: StandardMaterial3D = material(Color("#6e5e50"))
var tile_dark: StandardMaterial3D = material(Color("#625346"))
var wall_material: StandardMaterial3D = material(Color("#463a30"))
var casing: StandardMaterial3D = material(Color("#30261f"))
var idle: StandardMaterial3D = material(Color("#b39bd1"))
var power: StandardMaterial3D = material(Color("#ff964c"), true)
var ghost: StandardMaterial3D = material(Color("#e4cdac"), true)


func build(model: State) -> void:
	state = model
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	tiles = Node3D.new()
	equipment = Node3D.new()
	preview = Node3D.new()
	add_child(tiles)
	add_child(equipment)
	add_child(preview)
	for y: int in state.size.y:
		for x: int in state.size.x:
			var cell := Vector2i(x, y)
			var tile: StandardMaterial3D = tile_light if (x + y) % 2 == 0 else tile_dark
			var center: Vector3 = cell_to_world(cell)
			box(tiles, center + Vector3.DOWN * 0.12, Vector3(1.065, 0.24, 1.065), tile)
			if state.walls.has(cell):
				box(tiles, center + Vector3.UP * 0.18, Vector3(0.82, 0.36, 0.82), wall_material)
				box(tiles, center + Vector3.UP * 0.37, Vector3(0.59, 0.04, 0.11), idle)
	hover_frame = box(tiles, Vector3.ZERO, Vector3(1.095, 0.035, 1.095), ghost)
	hover_frame.hide()


func cell_to_world(cell: Vector2i) -> Vector3:
	var offset: Vector2 = Vector2(state.size) * 0.5 - Vector2(0.5, 0.5)
	return Vector3((cell.x - offset.x) * CELL, 0.0, (cell.y - offset.y) * CELL)


func world_to_cell(point: Vector3) -> Vector2i:
	var offset: Vector2 = Vector2(state.size) * 0.5
	return Vector2i((Vector2(point.x, point.z) / CELL + offset).floor())


func draw_equipment() -> void:
	clear_children(equipment)
	draw_terminal(state.generator, true)
	for cell: Vector2i in state.targets:
		draw_terminal(cell, false)
	for cell: Vector2i in state.pieces:
		var surface: StandardMaterial3D = power if state.powered.has(cell) else idle
		draw_wire(equipment, cell_to_world(cell), state.ports_at(cell), surface)


func draw_preview(cell: Vector2i, ports: int, selected: bool) -> void:
	clear_children(preview)
	hover_frame.visible = selected
	if selected:
		hover_frame.position = cell_to_world(cell) + Vector3.DOWN * 0.023
	if ports != 0:
		draw_wire(preview, cell_to_world(cell), ports, ghost)


func draw_terminal(cell: Vector2i, source: bool) -> void:
	var center: Vector3 = cell_to_world(cell)
	var surface: StandardMaterial3D = power if state.powered.has(cell) else idle
	var height: float = 0.3 if source else 0.22
	draw_wire(equipment, center, 0b1111, surface)
	box(equipment, center + Vector3.UP * height, Vector3(0.65, height * 2.0, 0.65), casing)
	if source:
		box(equipment, center + Vector3.UP * 0.62, Vector3(0.44, 0.07, 0.44), surface)
		box(equipment, center + Vector3.UP * 0.69, Vector3(0.2, 0.08, 0.2), surface)
	else:
		box(equipment, center + Vector3.UP * 0.45, Vector3(0.39, 0.08, 0.39), surface)


func draw_wire(parent: Node3D, center: Vector3, ports: int, surface: StandardMaterial3D) -> void:
	center.y = WIRE_Y
	box(parent, center, Vector3(0.22, 0.12, 0.22), surface)
	for side: int in State.DIRECTIONS.size():
		if (ports & (1 << side)) == 0:
			continue
		var direction: Vector2i = State.DIRECTIONS[side]
		var offset := Vector3(direction.x, 0, direction.y) * CELL * 0.25
		var dimensions := Vector3(0.16, 0.12, 0.16)
		dimensions.x += absf(direction.x) * 0.46
		dimensions.z += absf(direction.y) * 0.46
		box(parent, center + offset, dimensions, surface)


func box(parent: Node3D, center: Vector3, dimensions: Vector3, surface: StandardMaterial3D) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = surface
	instance.position = center
	parent.add_child(instance)
	return instance


func material(color: Color, unshaded: bool = false) -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.albedo_color = color
	surface.roughness = 0.85
	if unshaded:
		surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return surface


func clear_children(parent: Node3D) -> void:
	for child: Node in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
