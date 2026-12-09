extends Node3D

@export var height: float = 14.0
@export var sway: float = 1.6
@export var width: float = 0.35
@export var hold: float = 0.2
@export var shake_strength: float = 0.4

var ambient: float = 0.0

@onready var bolts: Array[MeshInstance3D] = [$Bolt, $Spark]
@onready var flash: MeshInstance3D = $Flash
@onready var glow: MeshInstance3D = $Glow
@onready var ring: MeshInstance3D = $Ring
@onready var light: OmniLight3D = $Light
@onready var bursts: Array[CPUParticles3D] = [$Sparks, $Burst, $Rays]


func _ready() -> void:
	for bolt: MeshInstance3D in bolts:
		bolt.mesh = ImmediateMesh.new()
	var environment: Environment = get_world_3d().environment
	if environment:
		ambient = environment.ambient_light_energy


func play_at(point: Vector3) -> void:
	global_position = point
	var top: Vector3 = point + Vector3(randf_range(-1.5, 1.5), height, randf_range(-1.5, 1.5))
	for index: int in bolts.size():
		var mesh: ImmediateMesh = bolts[index].mesh
		mesh.clear_surfaces()
		var main: PackedVector3Array = _points(top, point, 5, sway)
		_ribbon(mesh, main, width if index == 0 else width * 0.4)
		if index == 0:
			_branches(mesh, main)
	for burst: CPUParticles3D in bursts:
		burst.restart()
	var glow_material: ShaderMaterial = glow.material_override
	var tween: Tween = create_tween().set_parallel()
	for bolt: MeshInstance3D in bolts:
		var material: ShaderMaterial = bolt.material_override
		tween.tween_property(material, "shader_parameter/strength", 1.0, 0.04).from(0.0)
		tween.tween_property(material, "shader_parameter/strength", 0.0, 0.3).set_delay(hold)
	tween.tween_property(flash, "scale", Vector3.ONE * 0.01, 0.4).from(Vector3.ONE).set_ease(Tween.EASE_IN)
	tween.tween_property(glow_material, "shader_parameter/strength", 0.0, 0.8).from(1.0)
	tween.tween_property(ring.material_override, "shader_parameter/progress", 1.0, 0.35).from(0.0)
	tween.tween_property(light, "light_energy", 0.0, 0.6).from(12.0)
	tween.tween_method(_sky, 2.0, 0.0, 0.5)
	_shake()


func _branches(mesh: ImmediateMesh, main: PackedVector3Array) -> void:
	for _branch: int in 2:
		var start: Vector3 = main[randi_range(int(main.size() * 0.3), int(main.size() * 0.7))]
		var end: Vector3 = start + Vector3(randf_range(-2.0, 2.0), randf_range(-3.0, -1.5), randf_range(-2.0, 2.0))
		_ribbon(mesh, _points(start, end, 3, 0.6), width * 0.3)


func _points(from: Vector3, to: Vector3, levels: int, offset: float) -> PackedVector3Array:
	var points: PackedVector3Array = [from, to]
	for _level: int in levels:
		var next: PackedVector3Array = []
		for index: int in points.size() - 1:
			var middle: Vector3 = (points[index] + points[index + 1]) / 2.0
			var shift: Vector3 = Vector3(randf_range(-1.0, 1.0), randf_range(-0.3, 0.3), randf_range(-1.0, 1.0))
			middle += shift * offset
			next.append(points[index])
			next.append(middle)
		next.append(points[points.size() - 1])
		points = next
		offset /= 2.0
	return points


func _ribbon(mesh: ImmediateMesh, points: PackedVector3Array, size: float) -> void:
	var eye: Vector3 = get_viewport().get_camera_3d().global_position
	var last: int = points.size() - 1
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for index: int in points.size():
		var point: Vector3 = points[index]
		var along: Vector3 = points[mini(index + 1, last)] - points[maxi(index - 1, 0)]
		var t: float = float(index) / last
		var side: Vector3 = along.cross(eye - point).normalized() * size * lerpf(1.0, 0.6, t)
		mesh.surface_set_uv(Vector2(0.0, t))
		mesh.surface_add_vertex(point - side)
		mesh.surface_set_uv(Vector2(1.0, t))
		mesh.surface_add_vertex(point + side)
	mesh.surface_end()


func _shake() -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if shake_strength <= 0.0:
		return
	var shake: Tween = create_tween()
	for step: int in 10:
		var strength: float = shake_strength * (1.0 - step / 10.0)
		shake.tween_property(camera, "h_offset", randf_range(-strength, strength), 0.03)
		shake.parallel().tween_property(camera, "v_offset", randf_range(-strength, strength), 0.03)
	shake.tween_property(camera, "h_offset", 0.0, 0.04)
	shake.parallel().tween_property(camera, "v_offset", 0.0, 0.04)


func _sky(boost: float) -> void:
	var environment: Environment = get_world_3d().environment
	if environment:
		environment.ambient_light_energy = ambient + boost
