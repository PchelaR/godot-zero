class_name Health
extends Node

signal changed(current: int, maximum: int)
signal died

@export var maximum: int = 6

var current: int = 0


func _ready() -> void:
	current = maximum


func damage(amount: int) -> void:
	if current == 0:
		return
	current = maxi(current - amount, 0)
	changed.emit(current, maximum)
	if current == 0:
		died.emit()


func heal(amount: int) -> void:
	current = mini(current + amount, maximum)
	changed.emit(current, maximum)


func set_maximum(value: int) -> void:
	maximum = value
	current = mini(current, maximum)
	changed.emit(current, maximum)
