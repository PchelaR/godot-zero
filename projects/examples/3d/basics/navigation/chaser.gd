extends CharacterBody3D

@export var speed: float = 3.0
@export var repath_interval: float = 0.25
@export var target: Node3D

var repath_timer: float = 0.0

@onready var agent: NavigationAgent3D = $Agent
@onready var model: Node3D = $Model


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	repath_timer -= delta
	if repath_timer <= 0.0:
		repath_timer = repath_interval
		agent.target_position = target.global_position
	var direction: Vector3 = Vector3.ZERO
	if not agent.is_navigation_finished():
		direction = global_position.direction_to(agent.get_next_path_position())
		direction = Vector3(direction.x, 0.0, direction.z).normalized()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()
	if direction != Vector3.ZERO:
		model.rotation.y = atan2(-direction.x, -direction.z)
