class_name Interactable
extends Area3D

signal used(hero: Hero)


func use(hero: Hero) -> void:
	used.emit(hero)
