class_name Boss
extends CharacterBody3D

signal defeated

@export var speed: float = 2.5
@export var charge_speed: float = 11.0
@export var reach: float = 3.4
@export var slam_windup: float = 0.9
@export var charge_windup: float = 0.6
@export var shockwave_scene: PackedScene
@export var minion_scene: PackedScene
@export var windup_material: Material
@export var flash_material: Material
@export var dissolve_material: ShaderMaterial
@export var explosion_scene: PackedScene
@export var lightning_scene: PackedScene
@export var sunstrike_scene: PackedScene
@export var sunstrike_delay: float = 0.9

var awake: bool = false
var state: String = "idle"
var timer: float = 0.0
var next_attack: String = ""
var enraged: bool = false
var dying: bool = false
var charge_direction: Vector3 = Vector3.ZERO
var hero: Hero = null

@onready var model: Node3D = $Model
@onready var body: MeshInstance3D = $Model/Body
@onready var health: Health = $Health
@onready var equipment: Equipment = $Equipment
@onready var contact: Hitbox = $Contact
@onready var agent: NavigationAgent3D = $Agent
@onready var aura: Node3D = $Aura


func _ready() -> void:
	hero = get_tree().get_first_node_in_group("hero") as Hero
	add_to_group("enemies")


func wake() -> void:
	if awake:
		return
	awake = true
	_set_state("chase", 1.0)
	get_tree().call_group("impact", "shake", 0.6)
	get_tree().call_group("boss_bar", "track", self)


func _physics_process(delta: float) -> void:
	if not awake or dying:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	timer -= delta
	var to_hero: Vector3 = hero.global_position - global_position
	to_hero.y = 0.0
	var move: Vector3 = Vector3.ZERO
	match state:
		"chase":
			var sees: bool = _sees_hero()
			move = _path_to(hero.global_position) * speed * (1.3 if enraged else 1.0)
			_face(to_hero if sees else move)
			if sees and to_hero.length() < reach:
				equipment.attack()
				_set_state("recover", 0.9)
			elif sees and timer <= 0.0:
				_wind_up(to_hero)
		"windup":
			_face(to_hero)
			if timer <= 0.0:
				body.material_overlay = null
				if next_attack == "slam":
					_slam()
				elif next_attack == "sunstrike":
					_sunstrike()
				else:
					charge_direction = to_hero.normalized()
					contact.monitoring = true
					_set_state("charge", 1.0)
		"charge":
			move = charge_direction * charge_speed
			if timer <= 0.0 or is_on_wall():
				contact.monitoring = false
				get_tree().call_group("impact", "shake", 0.5 if is_on_wall() else 0.1)
				_set_state("recover", 2.0 if is_on_wall() else 1.0)
		"recover":
			if timer <= 0.0:
				_set_state("chase", randf_range(1.5, 3.0))
	velocity.x = move.x
	velocity.z = move.z
	move_and_slide()


func _path_to(goal: Vector3) -> Vector3:
	if agent.target_position.distance_to(goal) > 0.5:
		agent.target_position = goal
	var step: Vector3 = agent.get_next_path_position() - global_position
	step.y = 0.0
	if agent.is_navigation_finished() or step.length() < 0.1:
		step = goal - global_position
		step.y = 0.0
	return step.normalized()


func _sees_hero() -> bool:
	var eyes: Vector3 = global_position + Vector3.UP
	var query := PhysicsRayQueryParameters3D.create(eyes, hero.global_position + Vector3.UP * 0.5, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _wind_up(to_hero: Vector3) -> void:
	next_attack = "charge" if to_hero.length() > 6.0 else "slam"
	if enraged and next_attack == "charge" and randf() < 0.5:
		next_attack = "sunstrike"
	var windup: float = slam_windup if next_attack == "slam" else charge_windup
	_set_state("windup", windup * (0.7 if enraged else 1.0))
	body.material_overlay = windup_material
	model.scale = Vector3(1.15, 0.85, 1.15)
	create_tween().tween_property(model, "scale", Vector3.ONE, timer)


func _slam() -> void:
	var wave: Node3D = shockwave_scene.instantiate()
	get_parent().add_child(wave)
	wave.global_position = global_position + Vector3.DOWN * 1.4
	wave.scale = Vector3.ONE * 1.6
	(wave.get_node("Hitbox") as Area3D).collision_mask = 2
	get_tree().call_group("impact", "shake", 0.7)
	_set_state("recover", 1.2)


func _sunstrike() -> void:
	var point: Vector3 = hero.global_position + Vector3.DOWN * 0.8
	_effect(sunstrike_scene, point)
	_set_state("recover", 1.2)
	await get_tree().create_timer(sunstrike_delay).timeout
	var flat: Vector3 = hero.global_position - point
	flat.y = 0.0
	if not dying and flat.length() < 1.3:
		hero.hurtbox.take_hit(3, point)
	get_tree().call_group("impact", "shake", 0.6)


func _set_state(new_state: String, time: float) -> void:
	state = new_state
	timer = time


func _face(direction: Vector3) -> void:
	if direction.length() > 0.1:
		model.rotation.y = atan2(-direction.x, -direction.z)


func _enrage() -> void:
	enraged = true
	_effect(lightning_scene, global_position + Vector3.DOWN * 1.5)
	aura.call("play_at", global_position + Vector3.DOWN * 1.5)
	get_tree().call_group("impact", "shake", 0.8)
	for side: float in [-1.0, 1.0]:
		var minion: Enemy = minion_scene.instantiate()
		get_parent().add_child(minion)
		minion.global_position = global_position + Vector3(side * 5.0, 0.5, 0.0)
		minion.raise_alarm()


func _on_health_changed(current: int, maximum: int) -> void:
	if not enraged and current * 2 <= maximum:
		_enrage()


func _on_hurtbox_hit(_from: Vector3) -> void:
	wake()
	if state != "windup":
		body.material_overlay = flash_material
		get_tree().create_timer(0.06).timeout.connect(_clear_flash)


func _clear_flash() -> void:
	if not dying and state != "windup":
		body.material_overlay = null


func _on_health_died() -> void:
	dying = true
	remove_from_group("enemies")
	contact.monitoring = false
	body.material_overlay = null
	if equipment.weapon:
		equipment.weapon.process_mode = Node.PROCESS_MODE_DISABLED
		equipment.weapon.hide()
	$Shape.set_deferred("disabled", true)
	$Hurtbox.set_deferred("monitorable", false)
	Dissolve.start(model, dissolve_material, 0.6, 1.5)
	if enraged:
		aura.call("play_at", global_position)
	get_tree().call_group("impact", "shake", 1.0)
	var tween: Tween = create_tween()
	tween.tween_property(model, "rotation:x", -PI / 2.0, 0.6).set_ease(Tween.EASE_IN)
	tween.tween_callback(_effect.bind(explosion_scene, global_position + Vector3.DOWN * 1.5))
	tween.tween_interval(1.5)
	tween.tween_callback(defeated.emit)
	tween.tween_callback(queue_free)


func _effect(scene: PackedScene, point: Vector3) -> void:
	var effect: Node3D = scene.instantiate()
	get_parent().add_child(effect)
	effect.call("play_at", point)
	get_tree().create_timer(5.0).timeout.connect(effect.queue_free)
