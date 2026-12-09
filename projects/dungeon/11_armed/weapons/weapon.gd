class_name Weapon
extends Node3D

signal used
signal broken

var data: WeaponData

@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var hitbox: Hitbox = $Pivot/Hitbox


func _ready() -> void:
	hitbox.damage = data.damage
	hitbox.landed.connect(_on_hitbox_landed)


func attack() -> void:
	if not animation.is_playing():
		animation.play("swing")


func _on_hitbox_landed() -> void:
	if data.durability == 0:
		return
	data.durability -= 1
	used.emit()
	if data.durability == 0:
		broken.emit()
