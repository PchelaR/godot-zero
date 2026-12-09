extends Node3D

@export var duration: float = 1.6

@onready var circle: MeshInstance3D = $Circle
@onready var pillar: MeshInstance3D = $Pillar
@onready var aura: MeshInstance3D = $Aura
@onready var light: OmniLight3D = $Light
@onready var bursts: Array[CPUParticles3D] = [$Motes, $Pluses]


func play_at(_point: Vector3) -> void:
	for burst: CPUParticles3D in bursts:
		burst.restart()
	var circle_material: ShaderMaterial = circle.material_override
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(circle_material, "shader_parameter/reveal", 1.05, 0.35).from(0.0).set_ease(Tween.EASE_OUT)
	_pulse(tween, circle_material, 1.0)
	_pulse(tween, pillar.material_override, 0.9)
	_pulse(tween, aura.material_override, 0.8)
	tween.tween_property(light, "light_energy", 0.0, duration).from(3.0)


func _pulse(tween: Tween, material: ShaderMaterial, peak: float) -> void:
	tween.tween_property(material, "shader_parameter/strength", peak, 0.2).from(0.0)
	tween.tween_property(material, "shader_parameter/strength", 0.0, duration - 0.2).set_delay(0.2).set_ease(
		Tween.EASE_IN
	)
