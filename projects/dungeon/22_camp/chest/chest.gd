extends StaticBody3D

@export var item: ItemData

var opened: bool = false

@onready var animation: AnimationPlayer = $AnimationPlayer


func _on_interactable_used(hero: Hero) -> void:
	if opened:
		return
	var copy: ItemData = item.make_copy()
	if copy is ShieldData:
		hero.equipment.set_shield(copy as ShieldData)
	elif not hero.equipment.add(copy as WeaponData):
		return
	opened = true
	$Interactable.set_deferred("monitorable", false)
	animation.play("open")
