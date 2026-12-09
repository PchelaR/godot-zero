class_name Enemy
extends CharacterBody3D

@export var speed: float = 1.5
@export var knockback: float = 9.0
@export var friction: float = 30.0
@export var attack_range: float = 2.2
@export var windup: float = 0.5
@export var attack_cooldown: float = 1.5
@export var aggro_radius: float = 9.0
@export var lose_radius: float = 14.0
@export var chase_speed: float = 3.5
@export var jump_speed: float = 5.0

var wander: Vector3 = Vector3.ZERO
var wander_timer: float = 0.0
var push: Vector3 = Vector3.ZERO
var attack_timer: float = 0.0
var winding: float = -1.0
var chasing: bool = false
var hero: Node3D = null

@onready var model: Node3D = $Model
@onready var equipment: Equipment = $Equipment


func _ready() -> void:
	hero = get_tree().get_first_node_in_group("hero")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	attack_timer -= delta
	var move: Vector3 = Vector3.ZERO
	var to_hero: Vector3 = hero.global_position - global_position
	to_hero.y = 0.0
	var distance: float = to_hero.length()
	if not chasing and distance < aggro_radius:
		chasing = true
	elif chasing and distance > lose_radius:
		chasing = false
	if winding >= 0.0:
		winding -= delta
		_face(to_hero)
		if winding < 0.0:
			equipment.attack()
			attack_timer = attack_cooldown
	elif distance < attack_range and attack_timer <= 0.0:
		winding = windup
		model.scale = Vector3(1.2, 0.8, 1.2)
		create_tween().tween_property(model, "scale", Vector3.ONE, windup)
	elif chasing:
		_face(to_hero)
		if distance > attack_range * 0.8:
			move = to_hero / distance * chase_speed
		if is_on_wall() and is_on_floor():
			velocity.y = jump_speed
	else:
		wander_timer -= delta
		if wander_timer <= 0.0 or is_on_wall():
			wander_timer = randf_range(1.5, 3.0)
			wander = Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
		move = wander * speed
		_face(wander)
	push = push.move_toward(Vector3.ZERO, friction * delta)
	move += push
	velocity.x = move.x
	velocity.z = move.z
	move_and_slide()


func _on_hurtbox_hit(from: Vector3) -> void:
	chasing = true
	var away: Vector3 = global_position - from
	push = Vector3(away.x, 0.0, away.z).normalized() * knockback
	model.scale = Vector3.ONE * 1.3
	create_tween().tween_property(model, "scale", Vector3.ONE, 0.15)


func _on_health_died() -> void:
	queue_free()


func _face(direction: Vector3) -> void:
	if direction.length() > 0.1:
		model.rotation.y = atan2(-direction.x, -direction.z)
