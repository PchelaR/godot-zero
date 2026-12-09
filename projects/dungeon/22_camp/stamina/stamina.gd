class_name Stamina
extends Node

signal changed(current: float, maximum: float, exhausted: bool)

@export var maximum: float = 33.0
@export var regen: float = 12.0
@export var regen_delay: float = 0.6
@export var body: CharacterBody3D

var current: float = 0.0
var exhausted: bool = false
var idle: float = 0.0


func _ready() -> void:
	current = maximum


func _physics_process(delta: float) -> void:
	if not body.is_on_floor():
		idle = 0.0
		return
	idle += delta
	if idle < regen_delay or current == maximum:
		return
	current = minf(current + regen * delta, maximum)
	if current == maximum:
		exhausted = false
	changed.emit(current, maximum, exhausted)


func spend(amount: float) -> bool:
	if exhausted:
		return false
	idle = 0.0
	current = maxf(current - amount, 0.0)
	if current == 0.0:
		exhausted = true
	changed.emit(current, maximum, exhausted)
	return true


func can_use() -> bool:
	return not exhausted
