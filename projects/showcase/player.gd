class_name Player
extends CharacterBody2D

signal fired(origin: Vector2, direction: Vector2)
signal hurt(health: float)
signal moved(from: Vector2)
signal ammo_changed(rounds: int, capacity: int)

const MAGAZINE_SIZE: int = 30

@export var speed: float = 200.0
@export var acceleration: float = 1800.0
@export var fire_interval: float = 0.14
@export var spread: float = 0.04
@export var down_duration: float = 1.0
@export var max_health: float = 100.0

var aim: Vector2 = Vector2.RIGHT
var cooldown: float = 0.0
var rounds: int = MAGAZINE_SIZE
var clear_muzzle: bool = true
var down_time: float = 0.0
var health: float = 100.0
var touch: bool = false
var underground: bool = false

@onready var look: Node2D = $Look
@onready var gun: Polygon2D = $Look/Gun
@onready var muzzle: Marker2D = $Look/Muzzle
@onready var flash: Polygon2D = $Look/Flash
@onready var reach: Area2D = $Reach
@onready var reload_timer: Timer = $ReloadTimer


func _ready() -> void:
	reload_timer.timeout.connect(_refill_magazine)
	if OS.has_feature("web"):
		touch = JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches ? 1 : 0") == 1
	Engine.set_meta("touch", touch)


func _physics_process(delta: float) -> void:
	cooldown -= delta
	flash.visible = reload_timer.is_stopped() and clear_muzzle and cooldown > fire_interval - 0.05
	if down_time > 0.0:
		down_time -= delta
		velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta)
		move_and_slide()
		if down_time <= 0.0:
			modulate.a = 1.0
		return
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = velocity.move_toward(direction * speed, acceleration * delta)
	var from: Vector2 = global_position
	move_and_slide()
	moved.emit(from)
	aim = aim_direction(direction)
	look.rotation = aim.angle()
	_update_weapon()


func _update_weapon() -> void:
	if not reload_timer.is_stopped():
		return
	if Input.is_action_just_pressed("reload") and rounds < MAGAZINE_SIZE:
		_start_reload()
		return
	if Input.is_action_pressed("shoot") and cooldown <= 0.0:
		rounds -= 1
		cooldown = fire_interval
		ammo_changed.emit(rounds, MAGAZINE_SIZE)
		fired.emit(muzzle.global_position, aim.rotated(randf_range(-spread, spread)))
		if rounds == 0:
			_start_reload()


func _start_reload() -> void:
	gun.self_modulate.a = 0.45
	flash.hide()
	reload_timer.start()


func _refill_magazine() -> void:
	rounds = MAGAZINE_SIZE
	gun.self_modulate.a = 1.0
	ammo_changed.emit(rounds, MAGAZINE_SIZE)


func aim_direction(direction: Vector2) -> Vector2:
	var desired: Vector2 = direction if touch else get_global_mouse_position() - global_position
	return aim if desired.is_zero_approx() else desired.normalized()


func nearest_vehicle() -> Vehicle:
	var best: Vehicle = null
	for body: Node2D in reach.get_overlapping_bodies():
		var car: Vehicle = body as Vehicle
		if car == null or car.wrecked:
			continue
		if best == null or position.distance_to(car.position) < position.distance_to(best.position):
			best = car
	return best


func set_active(active: bool) -> void:
	visible = active
	velocity = Vector2.ZERO
	process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	collision_layer = 2 if active and not underground else 0


func set_metro_floor(below_street: bool) -> void:
	underground = below_street
	collision_layer = 0 if underground else 2
	collision_mask = CityBuilder.METRO_WALL_LAYER if underground else 5
	z_index = 2 if underground else 0
	flash.hide()
	cooldown = 0.0


func hit_by_car(car: Vehicle) -> void:
	if down_time > 0.0 or car.speed() < 160.0:
		return
	down_time = down_duration
	velocity = car.linear_velocity * 0.6
	modulate.a = 0.5
	take_damage(clampf((car.speed() - 120.0) * 0.2, 5.0, 60.0))


func take_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health = maxf(health - amount, 0.0)
	hurt.emit(health)


func reset() -> void:
	reload_timer.stop()
	_refill_magazine()
	health = max_health
	down_time = 0.0
	modulate.a = 1.0
	hurt.emit(health)
