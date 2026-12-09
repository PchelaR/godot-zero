class_name ExitLight
extends Area3D

@export_file("*.tscn") var target: String
@export var spawn: StringName = &""

@onready var portal: Node3D = $Portal
@onready var heal: Node3D = $Heal


func _ready() -> void:
	monitoring = false
	body_entered.connect(_on_body_entered)


func open() -> void:
	portal.call("play_at", global_position)
	set_deferred("monitoring", true)


func _on_body_entered(body: Node3D) -> void:
	var hero: Hero = body as Hero
	if hero == null:
		return
	set_deferred("monitoring", false)
	heal.global_position = hero.global_position + Vector3.DOWN * 0.8
	heal.call("play_at", hero.global_position)
	hero.health.heal(hero.health.maximum)
	await get_tree().create_timer(1.2).timeout
	GameState.travel(hero, target, spawn)
