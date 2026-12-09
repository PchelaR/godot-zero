class_name Equipment
extends Node

signal changed
signal weapon_broken(data: WeaponData)

@export var slot: Node3D
@export var starting_weapon: WeaponData
@export_flags_3d_physics var targets: int = 12

var weapon: Weapon = null


func _ready() -> void:
	if starting_weapon:
		equip(starting_weapon.make_copy() as WeaponData)


func current() -> WeaponData:
	return weapon.data if weapon else null


func equip(data: WeaponData) -> void:
	if weapon:
		weapon.queue_free()
	weapon = data.scene.instantiate() as Weapon
	weapon.data = data
	weapon.used.connect(changed.emit)
	weapon.broken.connect(_on_weapon_broken)
	slot.add_child(weapon)
	weapon.hitbox.collision_mask = targets
	changed.emit()


func attack() -> void:
	if weapon:
		weapon.attack()


func _on_weapon_broken() -> void:
	var data: WeaponData = weapon.data
	weapon.queue_free()
	weapon = null
	weapon_broken.emit(data)
	changed.emit()
