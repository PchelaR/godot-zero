class_name Bow
extends Node3D

signal changed(arrows: int)
signal hit

@export var arrow_scene: PackedScene
@export var arrows: int = 20
@export var starting_bow: BowData
@export var capacity: int = 4
@export var slow_motion: float = 0.3
@export var slow_cost: float = 4.0
@export var stamina: Stamina
@export var hand_model: Node3D
@export var back_model: Node3D
@export var nocked_arrow: Node3D
@export var bow_string: Node3D
@export var pull: float = 0.25
@export var charge_time: float = 0.8
@export var charge_glow: Node3D
@export var charge_gather: CPUParticles3D

var aiming: bool = false
var drawn: float = 0.0
var string_rest: float = 0.0
var bows: Array[BowData] = []
var data: BowData = null


func _ready() -> void:
	string_rest = bow_string.position.z
	if starting_bow:
		add_bow(starting_bow.make_copy() as BowData)


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func start_aim() -> void:
	if arrows == 0 or data == null:
		return
	aiming = true
	drawn = 0.0
	hand_model.visible = true
	back_model.visible = false


func process_aim(delta: float, in_air: bool) -> void:
	var real_delta: float = delta / Engine.time_scale
	drawn += real_delta
	var slow: bool = in_air and stamina.spend(slow_cost * real_delta)
	Engine.time_scale = slow_motion if slow else 1.0
	_show_charge()


func point(direction: Vector3) -> void:
	hand_model.global_basis = Basis.looking_at(direction)
	var pulled: float = string_rest + pull * draw_progress()
	bow_string.position.z = pulled
	nocked_arrow.position.z = pulled - 0.45
	nocked_arrow.visible = arrows > 0


func draw_progress() -> float:
	return minf(drawn / data.draw_time, 1.0)


func charged() -> bool:
	return aiming and drawn >= data.draw_time + charge_time


func shoot(target: Vector3) -> void:
	if drawn >= data.draw_time:
		arrows -= 1
		var arrow: Arrow = arrow_scene.instantiate()
		get_tree().current_scene.add_child(arrow)
		var start: Vector3 = nocked_arrow.global_position
		arrow.global_position = start
		arrow.shooter = self
		arrow.damage = data.damage * (2 if charged() else 1)
		arrow.launch((target - start).normalized())
		changed.emit(arrows)
	stop_aim()


func stop_aim() -> void:
	aiming = false
	hand_model.visible = false
	back_model.visible = true
	Engine.time_scale = 1.0
	charge_glow.visible = false
	charge_gather.emitting = false


func _show_charge() -> void:
	var amount: float = clampf((drawn - data.draw_time) / charge_time, 0.0, 1.0)
	var extra: float = minf(maxf(drawn - data.draw_time - charge_time, 0.0), 2.0)
	var pulse: float = 1.0 + sin(drawn * 25.0) * 0.12 * minf(extra * 4.0, 1.0)
	charge_glow.visible = amount > 0.0
	charge_glow.scale = Vector3.ONE * maxf(amount, 0.05) * (1.0 + extra * 0.3) * pulse
	charge_gather.emitting = amount > 0.0
	charge_gather.speed_scale = 1.0 + extra


func register_hit() -> void:
	hit.emit()


func add_arrows(count: int) -> void:
	arrows += count
	changed.emit(arrows)


func add_bow(new_bow: BowData) -> bool:
	if bows.size() >= capacity:
		return false
	bows.append(new_bow)
	if data == null:
		equip(new_bow)
	return true


func equip(new_data: BowData) -> void:
	data = new_data
	changed.emit(arrows)


func save_state() -> Dictionary:
	return {"bows": bows, "data": data, "arrows": arrows}


func load_state(state: Dictionary) -> void:
	bows = state.bows
	data = state.data
	arrows = state.arrows
	changed.emit(arrows)
