class_name Equipment
extends Node

signal changed
signal weapon_broken(data: ItemData)

@export var slot: Node3D
@export var shield_slot: Node3D
@export var starting_weapon: WeaponData
@export var starting_shield: ShieldData
@export_flags_3d_physics var targets: int = 12
@export var capacity: int = 4

var items: Array[WeaponData] = []
var index: int = 0
var weapon: Weapon = null
var shield_data: ShieldData = null
var shield: Shield = null


func _ready() -> void:
	if starting_weapon:
		add(starting_weapon.make_copy() as WeaponData)
	if starting_shield:
		set_shield(starting_shield.make_copy() as ShieldData)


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


func set_shield(data: ShieldData) -> void:
	if shield:
		shield.queue_free()
	shield_data = data
	shield = data.scene.instantiate() as Shield
	shield_slot.add_child(shield)
	_update_shield()
	changed.emit()


func two_handed() -> bool:
	return weapon != null and weapon.data.two_handed


func can_block() -> bool:
	return two_handed() or shield != null


func guard(on: bool) -> void:
	if two_handed():
		weapon.guard(on)
	elif shield:
		shield.raise(on)


func absorb() -> void:
	if two_handed():
		weapon.wear(1)
	elif shield_data:
		shield_data.durability -= 1
		changed.emit()
		if shield_data.durability <= 0:
			var data: ShieldData = shield_data
			shield.queue_free()
			shield = null
			shield_data = null
			weapon_broken.emit(data)
			changed.emit()


func _update_shield() -> void:
	if shield:
		shield.visible = not two_handed()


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
	_update_shield()
	changed.emit()


func _on_weapon_broken() -> void:
	var data: WeaponData = items[index]
	items.remove_at(index)
	weapon_broken.emit(data)
	_show(mini(index, maxi(items.size() - 1, 0)))
