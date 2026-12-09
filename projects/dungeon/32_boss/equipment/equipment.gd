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
@export var health: Health
@export var helmet_slot: Node3D
@export var drawn: bool = true

var items: Array[WeaponData] = []
var index: int = 0
var weapon: Weapon = null
var shield_data: ShieldData = null
var shield: Shield = null
var shields: Array[ShieldData] = []
var armor: Array[ArmorData] = []
var helmet: ArmorData = null


func _ready() -> void:
	if starting_weapon:
		add(starting_weapon.make_copy() as WeaponData)
	if starting_shield:
		set_shield(starting_shield.make_copy() as ShieldData)


func add(data: WeaponData) -> bool:
	if items.size() >= capacity:
		return false
	items.append(data)
	if weapon == null:
		_show(items.size() - 1)
	else:
		changed.emit()
	return true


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
			shields.erase(data)
			shield.queue_free()
			shield = null
			shield_data = null
			weapon_broken.emit(data)
			changed.emit()


func set_drawn(value: bool) -> void:
	if drawn == value:
		return
	drawn = value
	if weapon:
		weapon.set_drawn(drawn)
	_update_shield()


func _update_shield() -> void:
	if shield:
		shield.visible = not two_handed()
		shield.stow(not drawn)


func _show(new_index: int) -> void:
	if weapon:
		weapon.queue_free()
		weapon = null
	index = new_index
	if not items.is_empty():
		weapon = items[index].scene.instantiate() as Weapon
		weapon.data = items[index]
		weapon.drawn = drawn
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


func equip(new_index: int) -> void:
	_show(new_index)


func add_shield(data: ShieldData) -> bool:
	if shields.size() >= capacity:
		return false
	shields.append(data)
	if shield_data == null:
		set_shield(data)
	changed.emit()
	return true


func add_armor(data: ArmorData) -> bool:
	if armor.size() >= capacity:
		return false
	armor.append(data)
	if helmet == null:
		toggle_helmet(data)
	changed.emit()
	return true


func toggle_helmet(data: ArmorData) -> void:
	var was_worn: bool = helmet == data
	_take_off_helmet()
	if not was_worn:
		helmet = data
		helmet_slot.add_child(data.scene.instantiate())
		health.set_maximum(health.maximum + data.hearts)
	changed.emit()


func _take_off_helmet() -> void:
	if helmet == null:
		return
	for child: Node in helmet_slot.get_children():
		child.queue_free()
	health.set_maximum(health.maximum - helmet.hearts)
	helmet = null


func load_state(state: Dictionary) -> void:
	items = state.items
	shields = state.shields
	armor = state.armor
	if shield:
		shield.queue_free()
		shield = null
	shield_data = null
	if state.shield:
		set_shield(state.shield)
	_show(state.index)
	if state.helmet:
		toggle_helmet(state.helmet)
