extends Node3D

@export var duration: float = 2.0
@export var height: float = 4.0
@export var rings: int = 24
@export var segments: int = 32

@onready var funnel: Node3D = $Funnel
@onready var layers: Array[MeshInstance3D] = [$Funnel/Inner, $Funnel/Outer]
@onready var ground: MeshInstance3D = $Ground
@onready var light: OmniLight3D = $Light
@onready var embers: CPUParticles3D = $Embers


func _ready() -> void:
	layers[0].mesh = _build(0.7)
	layers[1].mesh = _build(1.0)


func play_at(point: Vector3) -> void:
	global_position = point
	embers.restart()
	var materials: Array[Material] = [ground.material_override]
	for layer: MeshInstance3D in layers:
		materials.append(layer.material_override)
	var tween: Tween = create_tween().set_parallel()
	for material: Material in materials:
		tween.tween_property(material, "shader_parameter/strength", 1.0, 0.25).from(0.0)
		tween.tween_property(material, "shader_parameter/strength", 0.0, 0.6).set_delay(duration - 0.6)
	(
		tween
		. tween_property(funnel, "scale", Vector3.ONE, 0.4)
		. from(Vector3(0.2, 0.1, 0.2))
		. set_ease(Tween.EASE_OUT)
		. set_trans(Tween.TRANS_BACK)
	)
	tween.tween_property(light, "light_energy", 0.0, duration).from(5.0)


func _radius(h: float) -> float:
	return 0.45 + exp(-h * 18.0) * 1.1 + pow(h, 3.0)


func _build(size: float) -> ArrayMesh:
	var vertices: PackedVector3Array = []
	var normals: PackedVector3Array = []
	var uvs: PackedVector2Array = []
	var indices: PackedInt32Array = []
	for ring: int in rings + 1:
		var h: float = float(ring) / rings
		var radius: float = _radius(h) * size
		for side: int in segments + 1:
			var turn: float = float(side) / segments
			var around: Vector3 = Vector3(cos(turn * TAU), 0.0, sin(turn * TAU))
			vertices.append(around * radius + Vector3.UP * h * height)
			normals.append(around)
			uvs.append(Vector2(turn, h))
	for ring: int in rings:
		for side: int in segments:
			var a: int = ring * (segments + 1) + side
			var b: int = a + segments + 1
			indices.append_array(PackedInt32Array([a, b, a + 1, a + 1, b, b + 1]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
