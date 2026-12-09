extends Node3D

@export var shake_strength: float = 0.6

var tween: Tween = null

@onready var flash: MeshInstance3D = $Flash
@onready var spikes: MeshInstance3D = $Spikes
@onready var ring: MeshInstance3D = $Ring
@onready var scorch: MeshInstance3D = $Scorch
@onready var fissure: MeshInstance3D = $Fissure
@onready var light: OmniLight3D = $Light
@onready var bursts: Array[CPUParticles3D] = [$Fireball, $Arcs, $Rays, $Embers]


func play_at(point: Vector3) -> void:
	global_position = point
	for burst: CPUParticles3D in bursts:
		burst.restart()
	var spikes_material: ShaderMaterial = spikes.material_override
	spikes_material.set_shader_parameter("seed", randf() * 100.0)
	if tween:
		tween.kill()
	tween = create_tween().set_parallel()
	tween.tween_property(flash, "scale", Vector3.ONE * 1.6, 0.06).from(Vector3.ONE * 0.2)
	tween.tween_property(flash, "scale", Vector3.ONE * 0.01, 0.3).set_delay(0.06).set_ease(Tween.EASE_IN)
	tween.tween_property(spikes, "scale", Vector3.ONE * 1.5, 0.1).from(Vector3.ONE * 0.4)
	tween.tween_property(spikes_material, "shader_parameter/fade", 1.0, 0.25).from(0.0)
	tween.tween_property(ring.material_override, "shader_parameter/progress", 1.0, 0.7).from(0.0).set_ease(
		Tween.EASE_OUT
	)
	tween.tween_property(scorch, "transparency", 1.0, 0.8).from(0.0).set_delay(0.5)
	var fissure_material: ShaderMaterial = fissure.material_override
	fissure_material.set_shader_parameter("seed", randf() * 10.0)
	tween.tween_property(fissure_material, "shader_parameter/strength", 1.0, 0.15).from(0.0)
	tween.tween_property(fissure_material, "shader_parameter/strength", 0.0, 0.5).set_delay(0.5).set_ease(Tween.EASE_IN)
	tween.tween_property(light, "light_energy", 0.0, 0.9).from(12.0).set_ease(Tween.EASE_OUT)
	_shake()


func _shake() -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if shake_strength <= 0.0:
		return
	var tween: Tween = create_tween()
	for step: int in 12:
		var strength: float = shake_strength * (1.0 - step / 12.0)
		tween.tween_property(camera, "h_offset", randf_range(-strength, strength), 0.035)
		tween.parallel().tween_property(camera, "v_offset", randf_range(-strength, strength), 0.035)
	tween.tween_property(camera, "h_offset", 0.0, 0.04)
	tween.parallel().tween_property(camera, "v_offset", 0.0, 0.04)
