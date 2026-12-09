extends Node2D

const Ground = preload("res://recipes/attack/destructible_ground.gd")
const GRAVITY: float = 500.0
const CRATER_RADIUS: float = 62.0
const TANK_SIZE: Vector2 = Vector2(44.0, 22.0)
const ARENA: Rect2 = Rect2(0.0, 0.0, 1152.0, 568.0)

var health: Array[int] = [3, 3]
var falling_speed: Array[float] = [0.0, 0.0]
var active: int = 0
var velocity: Vector2
var settling: bool = false

@onready var ground: Ground = $Ground
@onready var tanks: Array[Node2D] = [$Tank1, $Tank2]
@onready var barrels: Array[Node2D] = [$Tank1/Barrel, $Tank2/Barrel]
@onready var shell: Polygon2D = $Shell
@onready var angle: HSlider = $Panel/Controls/Angle
@onready var power: HSlider = $Panel/Controls/Power
@onready var fire: Button = $Panel/Controls/Fire
@onready var status: Label = $Panel/Status


func _ready() -> void:
	angle.value_changed.connect(func(_value: float) -> void: _refresh())
	power.value_changed.connect(func(_value: float) -> void: _refresh())
	fire.pressed.connect(_launch)
	$Panel/Controls/Reset.pressed.connect(_reset)
	_reset()


func _reset() -> void:
	ground.reset()
	active = 0
	settling = false
	shell.hide()
	for index: int in tanks.size():
		health[index] = 3
		falling_speed[index] = 0.0
		tanks[index].position = Vector2(148.0 if index == 0 else 1004.0, 0.0)
		tanks[index].show()
		_lower_tank(index, ARENA.end.y)
		barrels[index].rotation = _aim(index).angle()
	_refresh()


func _physics_process(delta: float) -> void:
	if shell.visible:
		_advance_shell(delta)
	if not settling:
		return
	var falling: bool = false
	for index: int in tanks.size():
		if health[index] == 0:
			continue
		falling_speed[index] += GRAVITY * delta
		if _lower_tank(index, falling_speed[index] * delta):
			falling = true
		else:
			falling_speed[index] = 0.0
	if not falling:
		settling = false
		active = 1 - active
		_refresh()


func _aim(index: int) -> Vector2:
	var direction: Vector2 = Vector2.from_angle(-deg_to_rad(angle.value))
	return direction if index == 0 else Vector2(-direction.x, direction.y)


func _launch() -> void:
	if fire.disabled:
		return
	var direction: Vector2 = _aim(active)
	shell.position = barrels[active].position + tanks[active].position + direction * 28.0
	velocity = direction * (200.0 + 7.0 * power.value)
	shell.show()
	_refresh()


func _advance_shell(delta: float) -> void:
	var from: Vector2 = shell.position
	var to: Vector2 = from + velocity * delta + Vector2.DOWN * GRAVITY * delta * delta * 0.5
	velocity.y += GRAVITY * delta
	var steps: int = maxi(1, ceili(from.distance_to(to)))
	for step: int in range(1, steps + 1):
		var point: Vector2 = from.lerp(to, float(step) / steps)
		if ground.is_solid(point) or _hits_tank(point):
			_impact(point)
			return
	shell.position = to
	if to.x < 0.0 or to.x >= ARENA.end.x or to.y >= ARENA.end.y:
		shell.hide()
		settling = true


func _hits_tank(point: Vector2) -> bool:
	for index: int in tanks.size():
		var center: Vector2 = tanks[index].position - Vector2.DOWN * TANK_SIZE.y * 0.5
		if health[index] > 0 and Rect2(center - TANK_SIZE * 0.5, TANK_SIZE).has_point(point):
			return true
	return false


func _impact(point: Vector2) -> void:
	ground.carve(point, CRATER_RADIUS)
	for index: int in tanks.size():
		var center: Vector2 = tanks[index].position - Vector2.DOWN * TANK_SIZE.y * 0.5
		if health[index] > 0 and center.distance_to(point) <= CRATER_RADIUS:
			health[index] -= 1
			tanks[index].visible = health[index] > 0
	shell.hide()
	settling = true


func _lower_tank(index: int, distance: float) -> bool:
	var tank: Node2D = tanks[index]
	var steps: int = maxi(1, ceili(distance))
	for step: int in steps:
		var foot: Vector2 = tank.position + Vector2.DOWN * (distance / steps)
		if ground.is_solid(foot + Vector2.LEFT * 17.0) or ground.is_solid(foot + Vector2.RIGHT * 17.0):
			return false
		tank.position = foot
		if foot.y >= ARENA.end.y:
			health[index] = 0
			tank.hide()
			return false
	return true


func _refresh() -> void:
	var finished: bool = health.has(0)
	fire.disabled = shell.visible or settling or finished
	angle.editable = not fire.disabled
	power.editable = not fire.disabled
	barrels[active].rotation = _aim(active).angle()
	$Panel/Controls/AngleLabel.text = "Угол %d°" % int(angle.value)
	$Panel/Controls/PowerLabel.text = "Сила %d%%" % int(power.value)
	var turn: String = "Ход танка %d" % (active + 1)
	if finished:
		turn = "Ничья" if health == [0, 0] else "Победил танк %d" % (2 if health[0] == 0 else 1)
	elif fire.disabled:
		turn = "Выстрел танка %d" % (active + 1)
	status.text = "%s   ·   Прочность %d : %d" % [turn, health[0], health[1]]
