extends Node3D

@export var duration: float = 0.2
@export var fade_time: float = 0.18
@export var radius: float = 1.45

var backhand: bool = false

@onready var arc: MeshInstance3D = $Arc
@onready var tip: Node3D = $Arc/Tip
@onready var sparks: CPUParticles3D = $Arc/Tip/Sparks
@onready var shader: ShaderMaterial = arc.material_override as ShaderMaterial


func play_at(point: Vector3) -> void:
	var direction: Vector3 = point - global_position
	direction.y = 0.0
	if direction.length() > 0.1:
		rotation.y = atan2(-direction.x, -direction.z)
	backhand = not backhand
	arc.scale.x = -1.0 if backhand else 1.0
	arc.rotation.z = randf_range(-0.4, 0.4)
	shader.set_shader_parameter("fade", 0.0)
	sparks.emitting = true
	var tween: Tween = create_tween()
	tween.tween_method(_swing, 0.0, 1.0, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(sparks.set_emitting.bind(false))
	tween.tween_property(shader, "shader_parameter/fade", 1.0, fade_time)


func _swing(progress: float) -> void:
	shader.set_shader_parameter("progress", progress)
	var sweep: float = shader.get_shader_parameter("sweep")
	var angle: float = lerpf(-sweep * 0.5, sweep * 0.5, progress)
	tip.position = Vector3(sin(angle), 0.0, -cos(angle)) * radius
