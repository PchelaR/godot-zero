extends StaticBody3D

@export var item: WeaponData

var opened: bool = false

@onready var animation: AnimationPlayer = $AnimationPlayer


func _on_interactable_used(hero: Hero) -> void:
	if opened:
		return
	opened = true
	hero.equipment.equip(item.make_copy() as WeaponData)
	animation.play("open")
