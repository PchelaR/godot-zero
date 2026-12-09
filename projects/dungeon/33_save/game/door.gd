extends Node3D

@export_file("*.tscn") var target: String
@export var spawn: StringName = &""


func _on_interactable_used(hero: Hero) -> void:
	GameState.travel(hero, target, spawn)
