extends Hero3D

@export var push_force: float = 0.15


func _physics_process(delta: float) -> void:
	super(delta)
	for index: int in get_slide_collision_count():
		var collision: KinematicCollision3D = get_slide_collision(index)
		var body: RigidBody3D = collision.get_collider() as RigidBody3D
		if body == null:
			continue
		var push: Vector3 = -collision.get_normal()
		push.y = 0.0
		body.apply_central_impulse(push.normalized() * push_force)
