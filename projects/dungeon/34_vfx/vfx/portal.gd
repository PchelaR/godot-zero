extends Node3D

@export var open_time: float = 0.8

var opened: bool = false

@onready var disc: MeshInstance3D = $Disc
@onready var flash: MeshInstance3D = $Flash
@onready var streaks: CPUParticles3D = $Streaks
@onready var light: OmniLight3D = $Light


func play_at(point: Vector3) -> void:
	if opened:
		_set_open(false)
		return
	global_position = point
	var camera: Camera3D = get_viewport().get_camera_3d()
	var to_camera: Vector3 = camera.global_position - global_position
	rotation.y = atan2(to_camera.x, to_camera.z)
	_set_open(true)


func _set_open(value: bool) -> void:
	opened = value
	streaks.emitting = value
	var goal: float = 1.0 if value else 0.0
	var tween: Tween = create_tween().set_parallel()
	if value:
		tween.tween_property(flash, "scale", Vector3.ONE * 0.01, 0.5).from(Vector3.ONE).set_ease(Tween.EASE_IN)
	(
		tween
		. tween_property(disc.material_override, "shader_parameter/open", goal, open_time)
		. set_delay(0.1 if value else 0.0)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT if value else Tween.EASE_IN)
	)
	tween.tween_property(light, "light_energy", goal * 4.0, open_time)
