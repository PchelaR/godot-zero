class_name Hero
extends CharacterBody3D

@export var speed: float = 5.0
@export var jump_speed: float = 6.0
@export var turn_speed: float = 12.0
@export var knockback: float = 8.0
@export var friction: float = 30.0

var push: Vector3 = Vector3.ZERO

@onready var model: Node3D = $Model
@onready var camera: Camera3D = get_viewport().get_camera_3d()
@onready var lock_on: LockOn = $LockOn
@onready var equipment: Equipment = $Equipment
@onready var reach: Area3D = $Reach
@onready var blink: AnimationPlayer = $Blink


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_speed
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction: Vector3 = camera.global_basis * Vector3(input.x, 0.0, input.y)
	direction = Vector3(direction.x, 0.0, direction.z).normalized() * input.length()
	push = push.move_toward(Vector3.ZERO, friction * delta)
	velocity.x = direction.x * speed + push.x
	velocity.z = direction.z * speed + push.z
	move_and_slide()
	if direction.length() > 0.1:
		var angle: float = atan2(-direction.x, -direction.z)
		model.rotation.y = lerp_angle(model.rotation.y, angle, turn_speed * delta)
	if is_instance_valid(lock_on.target):
		var to_target: Vector3 = lock_on.target.global_position - global_position
		model.rotation.y = atan2(-to_target.x, -to_target.z)
	if Input.is_action_just_pressed("lock_on"):
		lock_on.toggle()
	if Input.is_action_just_pressed("attack"):
		equipment.attack()
	if Input.is_action_just_pressed("use"):
		_use()
	if Input.is_action_just_pressed("switch_weapon"):
		equipment.switch()


func _use() -> void:
	for area: Area3D in reach.get_overlapping_areas():
		var interactable: Interactable = area as Interactable
		if interactable:
			interactable.use(self)
			return


func _on_hurtbox_hit(from: Vector3) -> void:
	var away: Vector3 = global_position - from
	push = Vector3(away.x, 0.0, away.z).normalized() * knockback
	blink.play("blink")


func _on_health_died() -> void:
	set_physics_process(false)
	$Hurtbox.set_deferred("monitorable", false)
	var tween: Tween = create_tween()
	tween.tween_property(model, "rotation:x", -PI / 2.0, 0.5).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(model, "position:y", -0.4, 0.5)
	tween.tween_interval(1.0)
	tween.tween_callback(_show_game_over)


func _show_game_over() -> void:
	get_tree().call_group("game_over", "open")
