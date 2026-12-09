extends CharacterBody3D

@export var speed: float = 5.0
@export var jump_speed: float = 6.0
@export var max_jumps: int = 2

var jumps_left: int = 0

@onready var camera: Camera3D = get_viewport().get_camera_3d()


func _physics_process(delta: float) -> void:
	if is_on_floor():
		jumps_left = max_jumps
	else:
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and jumps_left > 0:
		velocity.y = jump_speed
		jumps_left -= 1
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction: Vector3 = camera.global_basis * Vector3(input.x, 0.0, input.y)
	direction = Vector3(direction.x, 0.0, direction.z).normalized() * input.length()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()
