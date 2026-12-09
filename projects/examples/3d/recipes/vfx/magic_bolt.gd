extends Node3D

@export var speed: float = 13.0
@export var arc_height: float = 1.2

var flying: bool = false
var start: Vector3 = Vector3.ZERO
var target: Vector3 = Vector3.ZERO
var travelled: float = 0.0
var distance: float = 0.0

@onready var home: Vector3 = global_position
@onready var orb: MeshInstance3D = $Orb
@onready var trail: CPUParticles3D = $Trail
@onready var glitter: CPUParticles3D = $Glitter
@onready var impact: Node3D = $Impact
@onready var flash: MeshInstance3D = $Impact/Flash
@onready var spikes: MeshInstance3D = $Impact/Spikes
@onready var ring: MeshInstance3D = $Impact/Ring
@onready var burst: CPUParticles3D = $Impact/Burst
@onready var light: OmniLight3D = $Light


func _ready() -> void:
	impact.top_level = true
	_show(false)


func play_at(point: Vector3) -> void:
	start = home
	target = point + Vector3.UP * 0.6
	distance = start.distance_to(target)
	if distance < 0.5:
		return
	travelled = 0.0
	global_position = start
	_show(true)
	flying = true


func _process(delta: float) -> void:
	if not flying:
		return
	travelled += speed * delta
	var t: float = minf(travelled / distance, 1.0)
	global_position = start.lerp(target, t) + Vector3.UP * sin(t * PI) * arc_height
	orb.scale = Vector3.ONE * (1.0 + 0.2 * sin(travelled * 8.0))
	if t >= 1.0:
		flying = false
		_show(false)
		_hit()


func _hit() -> void:
	impact.global_position = target
	burst.restart()
	var spikes_material: ShaderMaterial = spikes.material_override
	spikes_material.set_shader_parameter("seed", randf() * 100.0)
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(flash, "scale", Vector3.ONE * 0.01, 0.3).from(Vector3.ONE).set_ease(Tween.EASE_IN)
	tween.tween_property(spikes, "scale", Vector3.ONE * 1.2, 0.1).from(Vector3.ONE * 0.3)
	tween.tween_property(spikes_material, "shader_parameter/fade", 1.0, 0.25).from(0.0)
	tween.tween_property(ring.material_override, "shader_parameter/progress", 1.0, 0.45).from(0.0)


func _show(on: bool) -> void:
	orb.visible = on
	light.visible = on
	trail.emitting = on
	glitter.emitting = on
