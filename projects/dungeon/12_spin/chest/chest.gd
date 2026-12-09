extends StaticBody3D

@export var item: WeaponData

var opened: bool = false

@onready var animation: AnimationPlayer = $AnimationPlayer


func _on_interactable_used(hero: Hero) -> void:
	if opened or not hero.equipment.add(item.make_copy() as WeaponData):
		return
	opened = true
	animation.play("open")
