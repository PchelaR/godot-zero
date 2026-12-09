extends Node3D

@export var delay: float = 0.8
@export var height: float = 20.0
@export var hold: float = 0.6

@onready var mark: MeshInstance3D = $Mark
@onready var layers: Array[MeshInstance3D] = [$Beam, $Core]
@onready var flash: MeshInstance3D = $Flash
@onready var waves: Array[MeshInstance3D] = [$Wave, $BigWave]
@onready var light: OmniLight3D = $Light
@onready var bursts: Array[CPUParticles3D] = [$Sparks, $Embers]


func play_at(point: Vector3) -> void:
	global_position = point
	var mark_material: ShaderMaterial = mark.material_override
	var warn: Tween = create_tween()
	warn.tween_property(mark_material, "shader_parameter/strength", 0.4, delay).from(0.0)
	await warn.finished
	var drop: Tween = create_tween().set_parallel()
	for layer: MeshInstance3D in layers:
		layer.scale = Vector3.ONE
		drop.tween_property(layer, "position:y", height / 2.0, 0.08).from(height * 1.5)
		drop.tween_property(layer.material_override, "shader_parameter/strength", 1.0, 0.08).from(0.0)
	await drop.finished
	_impact(mark_material)
	await get_tree().create_timer(hold).timeout
	var fade: Tween = create_tween().set_parallel()
	for layer: MeshInstance3D in layers:
		fade.tween_property(layer, "scale", Vector3(0.05, 1.0, 0.05), 0.35).set_ease(Tween.EASE_IN)
		fade.tween_property(layer.material_override, "shader_parameter/strength", 0.0, 0.35)


func _impact(mark_material: ShaderMaterial) -> void:
	for burst: CPUParticles3D in bursts:
		burst.restart()
	mark_material.set_shader_parameter("strength", 1.0)
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(flash, "scale", Vector3.ONE * 0.01, 0.35).from(Vector3.ONE).set_ease(Tween.EASE_IN)
	for index: int in waves.size():
		var wave: ShaderMaterial = waves[index].material_override
		tween.tween_property(wave, "shader_parameter/progress", 1.0, 0.35 + index * 0.25).from(0.0)
	tween.tween_property(mark_material, "shader_parameter/strength", 0.0, 1.5).set_ease(Tween.EASE_IN)
	tween.tween_property(light, "light_energy", 0.0, 1.0).from(12.0)
