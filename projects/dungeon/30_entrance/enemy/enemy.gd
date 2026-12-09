class_name Enemy
extends CharacterBody3D

@export var speed: float = 1.8
@export var chase_speed: float = 3.5
@export var jump_speed: float = 6.0
@export var knockback: float = 9.0
@export var friction: float = 30.0
@export var attack_range: float = 2.2
@export var windup: float = 0.5
@export var attack_cooldown: float = 1.5
@export var sight_range: float = 14.0
@export_range(0.0, 360.0) var sight_angle: float = 120.0
@export var notice_time: float = 1.0
@export var investigate_time: float = 6.0
@export var call_radius: float = 12.0
@export var forget_time: float = 5.0
@export var turn_speed: float = 7.0
@export var patrol_radius: float = 5.0
@export var sense_radius: float = 4.0
@export var hide_distance: float = 3.0
@export var hear_radius: float = 4.0
@export var search_time: float = 2.5
@export var archer: bool = false
@export var shoot_range: float = 12.0
@export var keep_distance: float = 7.0
@export var arrow_scene: PackedScene
@export var stagger_time: float = 0.4
@export var flash_material: Material
@export var windup_material: Material
@export var dissolve_material: ShaderMaterial
@export_enum("patrol", "guard", "rest") var role: String = "patrol"
@export var max_attackers: int = 2
@export var circle_distance: float = 4.5

var push: Vector3 = Vector3.ZERO
var attack_timer: float = 0.0
var winding: float = -1.0
var alert: bool = false
var awareness: float = 0.0
var investigate: Vector3 = Vector3.ZERO
var investigating: float = 0.0
var alarm_flash: float = 0.0
var search: float = 0.0
var search_yaw: float = 0.0
var heard_cooldown: float = 0.0
var patrol_points: Array[Vector3] = []
var patrol_index: int = 0
var wait: float = 0.0
var look_yaw: float = 0.0
var patrol_timer: float = 0.0
var checker: bool = false
var engaged: bool = false
var circle_side: float = 1.0
var scan: float = 0.0
var facing_yaw: float = 0.0
var stagger: float = 0.0
var dying: bool = false
var unseen: float = 0.0
var home: Vector3 = Vector3.ZERO
var hero: Hero = null

@onready var model: Node3D = $Model
@onready var eyes: Node3D = $Model/Eyes
@onready var equipment: Equipment = $Equipment
@onready var guard: Guard = $Guard
@onready var agent: NavigationAgent3D = $Agent
@onready var marker: Label3D = $Alert
@onready var body: MeshInstance3D = $Model/Body
@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	hero = get_tree().get_first_node_in_group("hero") as Hero
	home = global_position
	circle_side = [-1.0, 1.0].pick_random()
	var turn: float = randf() * TAU
	for index: int in 4:
		var angle: float = turn + TAU * index / 4.0
		patrol_points.append(home + Vector3(cos(angle), 0.0, sin(angle)) * patrol_radius)


func _physics_process(delta: float) -> void:
	if dying:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	attack_timer -= delta
	alarm_flash = maxf(alarm_flash - delta, 0.0)
	heard_cooldown = maxf(heard_cooldown - delta, 0.0)
	stagger = maxf(stagger - delta, 0.0)
	var sees: bool = _sees_hero()
	var to_hero: Vector3 = hero.global_position - global_position
	to_hero.y = 0.0
	var distance: float = to_hero.length()
	_update_awareness(sees, distance, delta)
	_update_marker()
	_set_guard(alert and winding < 0.0 and equipment.shield_data != null)
	var move: Vector3 = Vector3.ZERO
	var reach: float = shoot_range if archer else attack_range
	if stagger > 0.0:
		move = Vector3.ZERO
	elif winding >= 0.0:
		winding -= delta
		_face(to_hero)
		if winding < 0.0:
			body.material_overlay = null
			_strike()
	elif alert and sees and distance < reach and attack_timer <= 0.0:
		winding = windup
		body.material_overlay = windup_material
		model.scale = Vector3(1.2, 0.8, 1.2)
		create_tween().tween_property(model, "scale", Vector3.ONE, windup)
	elif alert:
		move = _chase(to_hero, distance, sees, reach)
	elif search > 0.0:
		search -= delta
		facing_yaw = search_yaw + sin(search * 2.5) * 1.1
		if sees:
			search = 0.0
		elif search <= 0.0 and checker:
			investigating = investigate_time
	elif investigating > 0.0:
		investigating -= delta
		if sees:
			_face(to_hero)
		else:
			move = _walk_to(investigate, speed * 1.5)
			_face(move)
	else:
		move = _routine(delta)
	if is_on_floor() and (_blocked(move) or _hero_above(distance)):
		velocity.y = jump_speed
	push = push.move_toward(Vector3.ZERO, friction * delta)
	velocity.x = move.x + push.x
	velocity.z = move.z + push.z
	move_and_slide()
	model.rotation.y = lerp_angle(model.rotation.y, facing_yaw, turn_speed * delta)
	var resting: bool = role == "rest" and not alert and search <= 0.0 and investigating <= 0.0
	model.position.y = lerpf(model.position.y, -0.35 if resting else 0.0, 8.0 * delta)


func notice(from: Vector3, strength: float) -> void:
	if alert:
		return
	awareness = maxf(awareness, strength)
	investigate = from
	investigating = 0.0
	search = search_time
	checker = not _someone_checks(from)
	var to_source: Vector3 = from - global_position
	search_yaw = atan2(-to_source.x, -to_source.z)


func hear_arrow(at: Vector3, from: Vector3) -> void:
	if heard_cooldown > 0.0 or global_position.distance_to(at) > hear_radius:
		return
	heard_cooldown = 1.5
	notice(from, 0.4)


func raise_alarm() -> void:
	if alert:
		return
	alert = true
	awareness = 1.0
	unseen = 0.0
	alarm_flash = 1.0
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var other: Enemy = node as Enemy
		if other and other.global_position.distance_to(global_position) < call_radius:
			other.raise_alarm()


func _update_awareness(sees: bool, distance: float, delta: float) -> void:
	if alert:
		unseen = 0.0 if sees else unseen + delta
		if unseen > forget_time:
			alert = false
			engaged = false
			checker = true
			awareness = 0.0
			investigate = hero.global_position
			investigating = investigate_time
		return
	var sense: float = sense_radius * (0.5 if hero.crouching else 1.0)
	if sees or distance < sense:
		var closeness: float = 1.0 - distance / sight_range
		var rate: float = 3.0 if distance < sense else 0.5 + closeness * 2.0
		if role == "rest":
			rate *= 0.5
		awareness += delta / notice_time * rate
		investigate = hero.global_position
		investigating = investigate_time
		if awareness >= 1.0:
			raise_alarm()
	else:
		awareness = maxf(awareness - delta * 0.3, 0.0)


func _update_marker() -> void:
	if alert:
		marker.text = "!"
		marker.visible = alarm_flash > 0.0
	else:
		marker.text = "?"
		marker.visible = awareness > 0.0 or investigating > 0.0 or search > 0.0


func _chase(to_hero: Vector3, distance: float, sees: bool, reach: float) -> Vector3:
	_face(to_hero)
	if distance > circle_distance + 3.0:
		engaged = false
	if not archer and not engaged and distance < circle_distance + 1.5:
		if _attackers() >= max_attackers:
			return _circle(to_hero)
		engaged = true
	if archer and distance < keep_distance:
		return _walk_to(global_position - to_hero.normalized() * 3.0, chase_speed)
	if archer and sees and distance < reach:
		return Vector3.ZERO
	if not archer and distance < attack_range * 0.8:
		return Vector3.ZERO
	return _walk_to(hero.global_position, chase_speed)


func _routine(delta: float) -> Vector3:
	if role == "patrol":
		return _patrol(delta)
	var to_home: Vector3 = home - global_position
	to_home.y = 0.0
	if to_home.length() > 0.8:
		var back: Vector3 = _walk_to(home, speed)
		_face(back)
		return back
	scan -= delta
	if scan <= 0.0 and role == "guard":
		scan = randf_range(2.5, 5.0)
		facing_yaw = randf_range(-PI, PI)
	return Vector3.ZERO


func _circle(to_hero: Vector3) -> Vector3:
	var away: Vector3 = -to_hero.normalized()
	var side: Vector3 = away.cross(Vector3.UP) * circle_side
	var goal: Vector3 = hero.global_position + (away + side * 0.6).normalized() * circle_distance
	return _walk_to(goal, speed * 1.5)


func _attackers() -> int:
	var count: int = 0
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var other: Enemy = node as Enemy
		if other and other != self and other.engaged:
			count += 1
	return count


func _someone_checks(point: Vector3) -> bool:
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var other: Enemy = node as Enemy
		if other == null or other == self or not other.checker:
			continue
		var busy: bool = other.search > 0.0 or other.investigating > 0.0
		if busy and other.investigate.distance_to(point) < 5.0:
			return true
	return false


func _patrol(delta: float) -> Vector3:
	if wait > 0.0:
		wait -= delta
		facing_yaw = look_yaw + sin(wait * 3.0) * 0.6
		return Vector3.ZERO
	var goal: Vector3 = patrol_points[patrol_index]
	var to_goal: Vector3 = goal - global_position
	to_goal.y = 0.0
	patrol_timer += delta
	if to_goal.length() < 0.6 or patrol_timer > 8.0:
		patrol_timer = 0.0
		patrol_index = (patrol_index + 1) % patrol_points.size()
		wait = randf_range(0.6, 1.2)
		look_yaw = facing_yaw
		return Vector3.ZERO
	var move: Vector3 = _walk_to(goal, speed)
	_face(move)
	return move


func _blocked(move: Vector3) -> bool:
	return move.length() > 0.1 and is_on_wall()


func _hero_above(distance: float) -> bool:
	return alert and distance < 2.5 and hero.global_position.y - global_position.y > 0.6


func _sees_hero() -> bool:
	var to_hero: Vector3 = hero.global_position - eyes.global_position
	if to_hero.length() > sight_range:
		return false
	if hero.hidden and to_hero.length() > hide_distance:
		return false
	var forward: Vector3 = -model.global_basis.z
	var flat: Vector3 = Vector3(to_hero.x, 0.0, to_hero.z)
	if not alert and forward.angle_to(flat) > deg_to_rad(sight_angle) / 2.0:
		return false
	var query := PhysicsRayQueryParameters3D.create(eyes.global_position, hero.global_position, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _walk_to(goal: Vector3, walk_speed: float) -> Vector3:
	if agent.target_position.distance_to(goal) > 0.5:
		agent.target_position = goal
	var step: Vector3 = agent.get_next_path_position() - global_position
	step.y = 0.0
	if agent.is_navigation_finished() or step.length() < 0.05:
		step = goal - global_position
		step.y = 0.0
		if step.length() < 0.3:
			return Vector3.ZERO
	return step.normalized() * walk_speed


func _strike() -> void:
	attack_timer = attack_cooldown
	if not archer:
		equipment.attack()
		return
	var arrow: Arrow = arrow_scene.instantiate()
	get_parent().add_child(arrow)
	arrow.targets = 2
	arrow.damage = 1
	arrow.speed = 28.0
	arrow.drop = 0.6
	var from: Vector3 = eyes.global_position
	var target: Vector3 = hero.global_position
	var flight: float = from.distance_to(target) / arrow.speed
	target += Vector3.UP * 0.5 * arrow.world_gravity * arrow.drop * flight * flight
	arrow.global_position = from
	arrow.launch((target - from).normalized())


func _set_guard(on: bool) -> void:
	if guard.active != on:
		guard.active = on
		equipment.guard(on)


func _on_hurtbox_hit(from: Vector3) -> void:
	if _sees_hero() or global_position.distance_to(hero.global_position) < 4.0:
		raise_alarm()
	else:
		notice(from, 0.6)
		checker = true
		for node: Node in get_tree().get_nodes_in_group("enemies"):
			var other: Enemy = node as Enemy
			if other and other != self and other.global_position.distance_to(global_position) < call_radius:
				other.notice(from, 0.3)
	var away: Vector3 = global_position - from
	push = Vector3(away.x, 0.0, away.z).normalized() * knockback
	winding = -1.0
	stagger = stagger_time
	body.material_overlay = flash_material
	get_tree().create_timer(0.06).timeout.connect(_clear_flash)
	model.scale = Vector3.ONE * 1.3
	create_tween().tween_property(model, "scale", Vector3.ONE, 0.15)


func _clear_flash() -> void:
	if not dying:
		body.material_overlay = null


func _on_health_died() -> void:
	dying = true
	remove_from_group("enemies")
	marker.hide()
	body.material_overlay = null
	if equipment.weapon:
		equipment.weapon.process_mode = Node.PROCESS_MODE_DISABLED
		equipment.weapon.hide()
	$Shape.set_deferred("disabled", true)
	hurtbox.set_deferred("monitorable", false)
	Dissolve.start(model, dissolve_material, 0.35, 0.9)
	var tween: Tween = create_tween()
	tween.tween_property(model, "rotation:x", -PI / 2.0, 0.35).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(model, "position:y", -0.4, 0.35)
	tween.tween_interval(0.9)
	tween.tween_callback(queue_free)


func _face(direction: Vector3) -> void:
	if direction.length() > 0.1:
		facing_yaw = atan2(-direction.x, -direction.z)
