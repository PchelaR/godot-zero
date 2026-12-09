class_name Interactable
extends Area3D

signal used(hero: Hero)

@export var prompt: String = "Открыть"


func use(hero: Hero) -> void:
	used.emit(hero)
