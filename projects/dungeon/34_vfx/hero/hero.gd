class_name Hero
extends CharacterBody3D

@export var speed: float = 5.0
@export var jump_speed: float = 5.0
@export var turn_speed: float = 12.0
@export var knockback: float = 8.0
@export var friction: float = 30.0
@export var hold_delay: float = 0.2
@export var charge_time: float = 1.0
@export var spin_speed: float = 6.0
@export var plunge_speed: float = 18.0
@export var recovery_time: float = 0.4
@export var shockwave_scene: PackedScene
@export var block_speed: float = 2.0
@export var tired_speed: float = 2.5
@export var climb_speed: float = 2.0
@export var climb_cost: float = 6.0
@export var climb_jump_cost: float = 8.0
@export var climb_jump_speed: float = 6.0
@export var glide_speed: float = 6.0
@export var glide_fall: float = 1.5
@export var glide_cost: float = 3.0
@export var safe_fall: float = 4.0
@export var deadly_fall: float = 12.0
@export var fall_step: float = 4.0
@export var aim_speed: float = 2.0
@export var acceleration: float = 40.0
@export var air_acceleration: float = 12.0
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12
@export var jump_cut: float = 0.5
@export var crouch_speed: float = 2.0
@export var dodge_cost: float = 8.0
@export var dust_scene: PackedScene
@export var lean_forward: float = 0.15
@export var lean_side: float = 0.35
@export var squash_return: float = 10.0
@export var combat_time: float = 5.0
@export var dissolve_material: ShaderMaterial

var push: Vector3 = Vector3.ZERO
var charge: float = -1.0
var spin_direction: Vector3 = Vector3.ZERO
var plunging: bool = false
var recovery: float = 0.0
var blocking: bool = false
var climbing: bool = false
var climb_boost: float = 0.0
var gliding: bool = false
var fall_from: float = 0.0
var was_on_floor: bool = true
var ground_velocity: Vector3 = Vector3.ZERO
var coyote: float = 0.0
var jump_buffer: float = 0.0
var squash: Vector3 = Vector3.ONE
var fall_speed: float = 0.0
var combat: float = 0.0
var crouching: bool = false
var crouch_amount: float = 0.0
var hidden: bool = false
var glide_armed: bool = false

@onready var model: Node3D = $Model
@onready var camera: Camera3D = get_viewport().get_camera_3d()
@onready var lock_on: LockOn = $LockOn
@onready var equipment: Equipment = $Equipment
@onready var reach: Area3D = $Reach
@onready var blink: AnimationPlayer = $Blink
@onready var guard: Guard = $Guard
@onready var dodge: Dodge = $Dodge
@onready var stamina: Stamina = $Stamina
@onready var wall_check: RayCast3D = $Model/WallCheck
@onready var head_check: RayCast3D = $Model/HeadCheck
@onready var ledge_check: RayCast3D = $Model/LedgeCheck
@onready var glider: Node3D = $Model/Glider
@onready var ground_check: RayCast3D = $GroundCheck
@onready var health: Health = $Health
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var bow: Bow = $Bow
@onready var dust: CPUParticles3D = $Dust
@onready var slash: Node3D = $Slash
@onready var whirl: Node3D = $Whirl
@onready var aim_marker: MeshInstance3D = $AimMarker


func _ready() -> void:
	GameState.arrive(self)


func _physics_process(delta: float) -> void:
	_track_fall()
	if climbing:
		_climb(delta)
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	if gliding:
		if is_on_floor() or not stamina.spend(glide_cost * delta):
			_set_gliding(false)
		else:
			velocity.y = maxf(velocity.y, -glide_fall)
	if plunging:
		velocity = Vector3(0.0, -plunge_speed, 0.0)
		move_and_slide()
		if is_on_floor():
			_land()
		return
	recovery = maxf(recovery - delta, 0.0)
	var can_move: bool = recovery == 0.0
	coyote = coyote_time if is_on_floor() else maxf(coyote - delta, 0.0)
	jump_buffer = maxf(jump_buffer - delta, 0.0)
	if Input.is_action_just_pressed("jump") and can_move:
		if gliding:
			_set_gliding(false)
		else:
			if coyote > 0.0 or ground_check.is_colliding():
				jump_buffer = jump_buffer_time
			if coyote == 0.0:
				glide_armed = true
	if Input.is_action_just_pressed("crouch") and is_on_floor():
		crouching = not crouching
	for action: StringName in [&"attack", &"block", &"dash"]:
		if Input.is_action_just_pressed(action):
			crouching = false
	if not is_on_floor():
		crouching = false
	if jump_buffer > 0.0 and coyote > 0.0 and can_move:
		crouching = false
		velocity.y = jump_speed
		squash = Vector3(0.8, 1.25, 0.8)
		jump_buffer = 0.0
		coyote = 0.0
	if Input.is_action_just_released("jump") and velocity.y > 0.0 and not gliding:
		velocity.y *= jump_cut
	if is_on_floor():
		glide_armed = false
	if glide_armed and velocity.y < 0.0 and not ground_check.is_colliding() and stamina.can_use():
		_set_gliding(true)
	var input: Vector2 = (
		Input.get_vector("move_left", "move_right", "move_up", "move_down") if can_move else Vector2.ZERO
	)
	var direction: Vector3 = camera.global_basis * Vector3(input.x, 0.0, input.y)
	direction = Vector3(direction.x, 0.0, direction.z).normalized() * input.length()
	if _try_climb(direction):
		return
	if Input.is_action_just_pressed("dash") and can_move and _can_dodge():
		var dash_direction: Vector3 = direction.normalized() if direction.length() > 0.1 else model.global_basis.z
		dodge.start(dash_direction)
		_puff(0.6)
	var wants_block: bool = Input.is_action_pressed("block") and equipment.can_block() and not equipment.is_spinning()
	if wants_block != blocking:
		blocking = wants_block
		guard.active = blocking
		equipment.guard(blocking)
		charge = -1.0
	if Input.is_action_just_pressed("bow") and can_move and not blocking:
		bow.start_aim()
	if bow.aiming and (Input.is_action_just_pressed("block") or Input.is_action_just_pressed("dash")):
		bow.stop_aim()
	if bow.aiming:
		bow.process_aim(delta, coyote == 0.0)
		if Input.is_action_just_released("bow"):
			bow.shoot(_aim_point())
	var current_speed: float = speed
	if gliding:
		current_speed = glide_speed
	elif bow.aiming:
		current_speed = aim_speed
	elif blocking:
		current_speed = block_speed
	elif charge > hold_delay:
		current_speed = 0.0
	elif crouching:
		current_speed = crouch_speed
	elif stamina.exhausted:
		current_speed = tired_speed
	push = push.move_toward(Vector3.ZERO, friction * delta)
	var move: Vector3 = direction * current_speed
	if equipment.is_spinning():
		move = spin_direction * spin_speed
	if dodge.is_dodging():
		move = dodge.velocity()
	var rate: float = acceleration if is_on_floor() else air_acceleration
	if equipment.is_spinning() or dodge.is_dodging():
		ground_velocity = move
	else:
		ground_velocity = ground_velocity.move_toward(move, rate * delta)
	velocity.x = ground_velocity.x + push.x
	velocity.z = ground_velocity.z + push.z
	fall_speed = -velocity.y
	move_and_slide()
	if is_on_floor() and not was_on_floor:
		_take_fall_damage()
		_soft_land()
	was_on_floor = is_on_floor()
	dust.emitting = is_on_floor() and dodge.is_dodging()
	var yaw_before: float = model.rotation.y
	if direction.length() > 0.1:
		var angle: float = atan2(-direction.x, -direction.z)
		model.rotation.y = lerp_angle(model.rotation.y, angle, turn_speed * delta)
	if is_instance_valid(lock_on.target):
		var to_target: Vector3 = lock_on.target.global_position - global_position
		model.rotation.y = atan2(-to_target.x, -to_target.z)
	if bow.aiming:
		var forward: Vector3 = -camera.global_basis.z
		model.rotation.y = atan2(-forward.x, -forward.z)
	crouch_amount = move_toward(crouch_amount, 1.0 if crouching else 0.0, delta * 6.0)
	var grass: Grass = get_tree().get_first_node_in_group("grass") as Grass
	hidden = crouching and grass != null and grass.covers(global_position)
	model.position.y = -0.25 * crouch_amount
	model.scale = Vector3(1.0, 1.0 - 0.3 * crouch_amount, 1.0)
	_animate_body(delta, yaw_before)
	if bow.aiming:
		bow.point((_aim_point() - bow.nocked_arrow.global_position).normalized())
	_show_aim_marker()
	if Input.is_action_just_pressed("lock_on"):
		lock_on.toggle()
	if Input.is_action_just_pressed("attack") or blocking or is_instance_valid(lock_on.target):
		combat = combat_time
	combat = maxf(combat - delta, 0.0)
	equipment.set_drawn(combat > 0.0 and not bow.aiming)
	if not blocking and not bow.aiming:
		_handle_attack(delta)
	if Input.is_action_just_pressed("use") and not bow.aiming:
		_use()


func _can_dodge() -> bool:
	return dodge.charges > 0 and not dodge.is_dodging() and stamina.spend(dodge_cost)


func _handle_attack(delta: float) -> void:
	if Input.is_action_just_pressed("attack") and not is_on_floor() and equipment.plunge():
		plunging = true
		_set_gliding(false)
		charge = -1.0
		return
	if Input.is_action_just_pressed("attack"):
		charge = 0.0
	elif charge >= 0.0 and Input.is_action_pressed("attack"):
		charge += delta
		if charge > hold_delay:
			equipment.hold(charge / charge_time)
	elif charge >= 0.0:
		var progress: float = charge / charge_time
		if progress >= 0.5:
			spin_direction = -model.global_basis.z
			equipment.spin(4 if progress >= 1.0 else 2)
			if equipment.weapon:
				whirl.call("play_at", global_position + Vector3.DOWN * 0.8)
		else:
			equipment.release()
			equipment.attack()
			if equipment.weapon:
				slash.call("play_at", global_position - model.global_basis.z)
		charge = -1.0


func _try_climb(direction: Vector3) -> bool:
	if direction.length() < 0.1 or blocking or plunging or bow.aiming or not stamina.can_use():
		return false
	if not wall_check.is_colliding():
		return false
	var wall: Node = wall_check.get_collider() as Node
	var normal: Vector3 = wall_check.get_collision_normal()
	if wall.is_in_group("no_climb") or absf(normal.y) > 0.3 or direction.normalized().dot(-normal) < 0.7:
		return false
	if not head_check.is_colliding() and ledge_check.is_colliding():
		_climb_onto_ledge()
		return true
	climbing = true
	velocity = Vector3.ZERO
	charge = -1.0
	_set_gliding(false)
	return true


func _climb(delta: float) -> void:
	_reset_body()
	if not wall_check.is_colliding() or stamina.exhausted or Input.is_action_just_pressed("dash"):
		_stop_climbing()
		return
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var normal: Vector3 = wall_check.get_collision_normal()
	var facing: Vector3 = -normal
	model.rotation.y = atan2(normal.x, normal.z)
	var right: Vector3 = facing.cross(Vector3.UP).normalized()
	var move: Vector3 = (right * input.x + Vector3.UP * -input.y) * climb_speed
	climb_boost = maxf(climb_boost - delta, 0.0)
	if Input.is_action_just_pressed("jump") and climb_boost == 0.0 and stamina.spend(climb_jump_cost):
		climb_boost = 0.3
	if climb_boost > 0.0:
		move = Vector3.UP * climb_jump_speed
	elif move.length() > 0.1:
		stamina.spend(climb_cost * delta)
	if move.y > 0.0 and not head_check.is_colliding() and ledge_check.is_colliding():
		_climb_onto_ledge()
		return
	velocity = move + facing * 0.5
	move_and_slide()
	if is_on_floor() and input.y > 0.1:
		_stop_climbing()


func _climb_onto_ledge() -> void:
	global_position = ledge_check.get_collision_point() + Vector3.UP * 0.9
	_stop_climbing()


func _stop_climbing() -> void:
	ground_velocity = Vector3.ZERO
	climbing = false
	climb_boost = 0.0
	velocity = Vector3.ZERO


func _set_gliding(value: bool) -> void:
	gliding = value
	glide_armed = false
	glider.visible = value


func _track_fall() -> void:
	if is_on_floor() or climbing or gliding:
		fall_from = global_position.y
	else:
		fall_from = maxf(fall_from, global_position.y)


func _take_fall_damage() -> void:
	var drop: float = fall_from - global_position.y
	if drop <= safe_fall:
		return
	if drop >= deadly_fall:
		health.damage(health.maximum)
	else:
		health.damage(1 + int((drop - safe_fall) / fall_step))
	blink.play("blink")


func _aim_point() -> Vector3:
	var from: Vector3 = camera.global_position
	var to: Vector3 = from - camera.global_basis.z * 100.0
	var query := PhysicsRayQueryParameters3D.create(from, to, 1 | 4)
	query.collide_with_areas = true
	query.exclude = [get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return hit.position if hit else to


func _show_aim_marker() -> void:
	var material: ShaderMaterial = aim_marker.material_override
	material.set_shader_parameter("strength", 1.0 if bow.aiming else 0.0)
	if not bow.aiming:
		return
	aim_marker.global_position = _aim_point()
	aim_marker.look_at(camera.global_position)
	aim_marker.scale = Vector3.ONE * (1.6 if bow.charged() else 1.0)


func _land() -> void:
	plunging = false
	get_tree().call_group("impact", "shake", 0.7)
	squash = Vector3(1.4, 0.6, 1.4)
	_puff(1.5)
	_take_fall_damage()
	was_on_floor = true
	recovery = recovery_time
	equipment.land()
	var wave: Shockwave = shockwave_scene.instantiate()
	wave.position = global_position + Vector3.DOWN * 0.8
	wave.landed.connect(equipment.wear.bind(1))
	get_parent().add_child(wave)


func _soft_land() -> void:
	if fall_speed < 3.0:
		return
	var amount: float = clampf(fall_speed / 15.0, 0.1, 0.35)
	squash = Vector3(1.0 + amount, 1.0 - amount, 1.0 + amount)
	_puff(amount * 3.0)


func _puff(size: float) -> void:
	var puff: CPUParticles3D = dust_scene.instantiate()
	get_parent().add_child(puff)
	puff.global_position = global_position + Vector3.DOWN * 0.85
	puff.scale = Vector3.ONE * size
	puff.emitting = true


func _animate_body(delta: float, yaw_before: float) -> void:
	squash = squash.lerp(Vector3.ONE, 1.0 - exp(-squash_return * delta))
	model.scale = squash * Vector3(1.0, 1.0 - 0.3 * crouch_amount, 1.0)
	var flat: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var forward: float = 0.0
	var side: float = 0.0
	if is_on_floor() and not gliding and not bow.aiming:
		forward = -lean_forward * minf(flat.length() / speed, 1.0)
		var turn_rate: float = angle_difference(yaw_before, model.rotation.y) / delta
		side = clampf(turn_rate * 0.05, -1.0, 1.0) * lean_side * minf(flat.length() / speed, 1.0)
	var weight: float = 1.0 - exp(-10.0 * delta)
	model.rotation.x = lerpf(model.rotation.x, forward, weight)
	model.rotation.z = lerpf(model.rotation.z, side, weight)


func _reset_body() -> void:
	squash = Vector3.ONE
	model.scale = Vector3.ONE
	model.rotation.x = 0.0
	model.rotation.z = 0.0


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
	combat = combat_time


func _on_guard_blocked(from: Vector3) -> void:
	var away: Vector3 = global_position - from
	push = Vector3(away.x, 0.0, away.z).normalized() * knockback * 0.4
	equipment.absorb()


func _on_health_died() -> void:
	set_physics_process(false)
	$Hurtbox.set_deferred("monitorable", false)
	Dissolve.start(model, dissolve_material, 0.5, 1.0)
	var tween: Tween = create_tween()
	tween.tween_property(model, "rotation:x", -PI / 2.0, 0.5).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(model, "position:y", -0.4, 0.5)
	tween.tween_interval(1.0)
	tween.tween_callback(_show_game_over)


func _show_game_over() -> void:
	get_tree().call_group("game_over", "open")


func action_hint(touch: bool) -> String:
	if bow.aiming:
		return "Отпустите Л — выстрел, Щ — отмена" if touch else "Отпустите R — выстрел, ПКМ — отмена"
	if climbing:
		return "Р — отпустить стену" if touch else "Shift — отпустить стену"
	if gliding:
		return "П — сложить параплан" if touch else "Пробел — сложить параплан"
	var high: bool = not is_on_floor() and coyote == 0.0 and not ground_check.is_colliding()
	if high and stamina.can_use() and not plunging:
		return "П — раскрыть параплан" if touch else "Пробел — раскрыть параплан"
	if hidden:
		return "Вы в траве: враги не видят вас издалека"
	return ""


func save_state() -> Dictionary:
	return {
		"health": health.current,
		"maximum": health.maximum,
		"equipment":
		{
			"items": equipment.items,
			"index": equipment.index,
			"shields": equipment.shields,
			"shield": equipment.shield_data,
			"armor": equipment.armor,
			"helmet": equipment.helmet,
		},
		"bow": bow.save_state(),
	}


func load_state(state: Dictionary) -> void:
	equipment.load_state(state.equipment)
	bow.load_state(state.bow)
	health.set_maximum(state.maximum)
	health.current = state.health
	health.changed.emit(health.current, health.maximum)
