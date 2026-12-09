class_name Equipment
extends Node

signal changed
signal weapon_broken(data: WeaponData)

@export var slot: Node3D
@export var starting_weapon: WeaponData
@export_flags_3d_physics var targets: int = 12
@export var capacity: int = 4

var items: Array[WeaponData] = []
var index: int = 0
var weapon: Weapon = null


func _ready() -> void:
	if starting_weapon:
		add(starting_weapon.make_copy() as WeaponData)


func add(data: WeaponData) -> bool:
	if items.size() >= capacity:
		return false
	items.append(data)
	_show(items.size() - 1)
	return true


func switch() -> void:
	if items.size() > 1:
		_show((index + 1) % items.size())


func attack() -> void:
	if weapon:
		weapon.attack()


func hold(progress: float) -> void:
	if weapon:
		weapon.hold(progress)


func release() -> void:
	if weapon:
		weapon.release()


func spin(turns: int) -> void:
	if weapon:
		weapon.spin(turns)


func is_spinning() -> bool:
	return weapon != null and weapon.is_spinning()


func wear(amount: int) -> void:
	if weapon:
		weapon.wear(amount)


func plunge() -> bool:
	if weapon == null:
		return false
	weapon.plunge()
	return true


func land() -> void:
	if weapon:
		weapon.land()


func _show(new_index: int) -> void:
	if weapon:
		weapon.queue_free()
		weapon = null
	index = new_index
	if not items.is_empty():
		weapon = items[index].scene.instantiate() as Weapon
		weapon.data = items[index]
		weapon.used.connect(changed.emit)
		weapon.broken.connect(_on_weapon_broken)
		slot.add_child(weapon)
		weapon.hitbox.collision_mask = targets
	changed.emit()


func _on_weapon_broken() -> void:
	var data: WeaponData = items[index]
	items.remove_at(index)
	weapon_broken.emit(data)
	_show(mini(index, maxi(items.size() - 1, 0)))
