class_name Hitbox
extends Area3D

signal landed

@export var damage: int = 1


func _on_area_entered(area: Area3D) -> void:
	var hurtbox: Hurtbox = area as Hurtbox
	if hurtbox and hurtbox.take_hit(damage, global_position):
		landed.emit()
