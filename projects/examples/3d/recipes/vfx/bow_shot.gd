extends Node3D

@export var charge_time: float = 0.35

var busy: bool = false

@onready var charge: MeshInstance3D = $Charge
@onready var gather: CPUParticles3D = $Gather
@onready var beam: MeshInstance3D = $Beam
@onready var impact: Node3D = $Impact
@onready var marker: MeshInstance3D = $Impact/Marker
@onready var flash: MeshInstance3D = $Impact/Flash
@onready var spikes: MeshInstance3D = $Impact/Spikes
@onready var ring: MeshInstance3D = $Impact/Ring
@onready var light: OmniLight3D = $Impact/Light
@onready var bursts: Array[CPUParticles3D] = [$Impact/Rays, $Impact/Sparks]


func _ready() -> void:
	impact.top_level = true
	beam.top_level = true


func play_at(point: Vector3) -> void:
	if busy:
		return
	busy = true
	var target: Vector3 = point + Vector3.UP * 0.8
	impact.global_position = target
	var marker_material: ShaderMaterial = marker.material_override
	marker_material.set_shader_parameter("strength", 1.0)
	gather.restart()
	var aim: Tween = create_tween()
	aim.tween_property(charge, "scale", Vector3.ONE, charge_time).from(Vector3.ONE * 0.1)
	await aim.finished
	charge.scale = Vector3.ONE * 0.01
	marker_material.set_shader_parameter("strength", 0.0)
	_fire_beam(global_position, target)
	await get_tree().create_timer(0.08).timeout
	_hit()
	await get_tree().create_timer(0.6).timeout
	busy = false


func _fire_beam(from: Vector3, to: Vector3) -> void:
	beam.look_at_from_position((from + to) / 2.0, to, Vector3.UP)
	var length: float = from.distance_to(to)
	var tween: Tween = create_tween()
	tween.tween_property(beam, "scale", Vector3(0.01, 0.01, length), 0.25).from(Vector3(0.35, 0.35, length))


func _hit() -> void:
	for burst: CPUParticles3D in bursts:
		burst.restart()
	var spikes_material: ShaderMaterial = spikes.material_override
	spikes_material.set_shader_parameter("seed", randf() * 100.0)
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(flash, "scale", Vector3.ONE * 0.01, 0.3).from(Vector3.ONE * 1.4).set_ease(Tween.EASE_IN)
	tween.tween_property(spikes, "scale", Vector3.ONE * 1.2, 0.1).from(Vector3.ONE * 0.3)
	tween.tween_property(spikes_material, "shader_parameter/fade", 1.0, 0.25).from(0.0)
	tween.tween_property(ring.material_override, "shader_parameter/progress", 1.0, 0.5).from(0.0)
	tween.tween_property(light, "light_energy", 0.0, 0.8).from(8.0)
