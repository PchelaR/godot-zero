class_name Weapon
extends Node3D

signal used
signal broken

@export var half_material: Material
@export var charged_material: Material

var data: WeaponData
var spins_left: int = 0

@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var pivot: Node3D = $Pivot
@onready var blade: MeshInstance3D = $Pivot/Blade
@onready var hitbox: Hitbox = $Pivot/Hitbox
@onready var trail: CPUParticles3D = $Pivot/Trail


func _ready() -> void:
	hitbox.damage = data.damage
	hitbox.landed.connect(_on_hitbox_landed)


func _process(_delta: float) -> void:
	trail.emitting = animation.is_playing() and pivot.visible


func attack() -> void:
	if not animation.is_playing():
		animation.play("swing", -1.0, data.attack_speed)


func hold(progress: float) -> void:
	if animation.is_playing():
		return
	pivot.visible = true
	pivot.rotation = Vector3(0.0, 1.2, 0.0)
	if progress >= 1.0:
		blade.material_override = charged_material
	elif progress >= 0.5:
		blade.material_override = half_material
	else:
		blade.material_override = null


func release() -> void:
	blade.material_override = null
	if not animation.is_playing():
		pivot.visible = false


func spin(turns: int) -> void:
	blade.material_override = null
	spins_left = turns - 1
	animation.play("spin")


func is_spinning() -> bool:
	return animation.is_playing() and animation.current_animation == "spin"


func plunge() -> void:
	animation.stop()
	blade.material_override = null
	pivot.visible = true
	pivot.rotation = Vector3(-1.4, 0.0, 0.0)


func land() -> void:
	pivot.visible = false


func guard(on: bool) -> void:
	if animation.is_playing():
		return
	pivot.visible = on
	pivot.rotation = Vector3(0.0, 1.57, 0.0)


func wear(amount: int) -> void:
	if data.durability == 0:
		return
	data.durability = maxi(data.durability - amount, 0)
	used.emit()
	if data.durability == 0:
		broken.emit()


func _on_hitbox_landed() -> void:
	wear(1)


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "spin" and spins_left > 0:
		spins_left -= 1
		animation.play("spin")
