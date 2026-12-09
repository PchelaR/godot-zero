class_name Shockwave
extends Node3D

signal landed

@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var hitbox: Hitbox = $Hitbox


func _ready() -> void:
	hitbox.landed.connect(landed.emit)
	animation.play("burst")


func _on_animation_player_animation_finished(_name: StringName) -> void:
	queue_free()
