extends Node3D

@export var fade_time: float = 0.8

var active: bool = false

@onready var sigil: MeshInstance3D = $Sigil
@onready var flames: MeshInstance3D = $Flames
@onready var embers: CPUParticles3D = $Embers
@onready var light: OmniLight3D = $Light


func play_at(point: Vector3) -> void:
	if active:
		_set_active(false)
		return
	global_position = point
	_set_active(true)


func _set_active(value: bool) -> void:
	active = value
	embers.emitting = value
	var goal: float = 1.0 if value else 0.0
	var sigil_material: ShaderMaterial = sigil.material_override
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(sigil_material, "shader_parameter/reveal", goal * 1.05, fade_time)
	tween.tween_property(sigil_material, "shader_parameter/strength", goal, fade_time)
	tween.tween_property(flames.material_override, "shader_parameter/strength", goal, fade_time).set_delay(
		0.3 if value else 0.0
	)
	tween.tween_property(light, "light_energy", goal * 3.0, fade_time)
