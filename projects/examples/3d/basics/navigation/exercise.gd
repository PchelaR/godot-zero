extends CharacterBody3D

@export var speed: float = 3.0
@export var sight_distance: float = 6.0
@export var target: Node3D
@export var patrol_points: Array[Vector3] = [Vector3(-6, 0, -6), Vector3(6, 0, -6), Vector3(6, 0, 6), Vector3(-6, 0, 6)]

var patrol_index: int = 0

@onready var agent: NavigationAgent3D = $Agent


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if global_position.distance_to(target.global_position) < sight_distance:
		agent.target_position = target.global_position
	else:
		if agent.is_navigation_finished():
			patrol_index = (patrol_index + 1) % patrol_points.size()
		agent.target_position = patrol_points[patrol_index]
	var direction: Vector3 = Vector3.ZERO
	if not agent.is_navigation_finished():
		direction = global_position.direction_to(agent.get_next_path_position())
		direction = Vector3(direction.x, 0.0, direction.z).normalized()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()
