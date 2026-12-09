extends Node3D

@export var turn_speed: float = 0.8
@export var calm_color: Color = Color("#c8a6dc")
@export var alarm_color: Color = Color("#e8552f")

var material: StandardMaterial3D

@onready var ray: RayCast3D = $Ray
@onready var beam: MeshInstance3D = $Ray/Beam


func _ready() -> void:
	material = beam.mesh.surface_get_material(0).duplicate() as StandardMaterial3D
	beam.material_override = material


func _physics_process(delta: float) -> void:
	rotate_y(turn_speed * delta)
	var length: float = ray.target_position.length()
	if ray.is_colliding():
		length = ray.global_position.distance_to(ray.get_collision_point())
	beam.scale.z = length
	beam.position.z = -length / 2.0
	var sees_hero: bool = ray.is_colliding() and ray.get_collider() is Hero3D
	material.albedo_color = alarm_color if sees_hero else calm_color
