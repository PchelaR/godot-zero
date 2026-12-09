class_name Weapon
extends Node3D

signal used
signal broken

@export var half_material: Material
@export var charged_material: Material
@export var hand_position: Vector3 = Vector3(0.45, -0.15, -0.1)
@export var hand_direction: Vector3 = Vector3(0.25, -0.8, -1.0)
@export var back_position: Vector3 = Vector3(-0.35, 0.75, 0.66)
@export var back_direction: Vector3 = Vector3(0.45, -1.0, 0.0)

var data: WeaponData
var spins_left: int = 0
var drawn: bool = true
var pose: Tween

@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var pivot: Node3D = $Pivot
@onready var blade: MeshInstance3D = $Pivot/Blade
@onready var hitbox: Hitbox = $Pivot/Hitbox
@onready var trail: CPUParticles3D = $Pivot/Trail


func _ready() -> void:
	hitbox.damage = data.damage
	hitbox.landed.connect(_on_hitbox_landed)
	pivot.transform = _rest_transform()


func _process(_delta: float) -> void:
	trail.emitting = animation.is_playing()


func set_drawn(value: bool) -> void:
	if drawn == value:
		return
	drawn = value
	rest()


func rest() -> void:
	if animation.is_playing():
		return
	blade.material_override = null
	_stop_pose()
	pose = create_tween()
	pose.tween_property(pivot, "transform", _rest_transform(), 0.15).set_trans(Tween.TRANS_SINE)


func attack() -> void:
	if not animation.is_playing():
		_stop_pose()
		animation.play("swing", -1.0, data.attack_speed)


func hold(progress: float) -> void:
	if animation.is_playing():
		return
	_set_pose(Vector3(0.0, 1.2, 0.0))
	if progress >= 1.0:
		blade.material_override = charged_material
	elif progress >= 0.5:
		blade.material_override = half_material
	else:
		blade.material_override = null


func release() -> void:
	rest()


func spin(turns: int) -> void:
	blade.material_override = null
	_stop_pose()
	spins_left = turns - 1
	animation.play("spin")


func is_spinning() -> bool:
	return animation.is_playing() and animation.current_animation == "spin"


func plunge() -> void:
	animation.stop()
	blade.material_override = null
	_set_pose(Vector3(-1.4, 0.0, 0.0))


func land() -> void:
	rest()


func guard(on: bool) -> void:
	if animation.is_playing():
		return
	if on:
		_set_pose(Vector3(0.0, 1.57, 0.0))
	else:
		rest()


func wear(amount: int) -> void:
	if data.durability == 0:
		return
	data.durability = maxi(data.durability - amount, 0)
	used.emit()
	if data.durability == 0:
		broken.emit()


func _rest_transform() -> Transform3D:
	if drawn:
		return Transform3D(Basis.looking_at(hand_direction), hand_position)
	return Transform3D(Basis.looking_at(back_direction, Vector3.BACK), back_position)


func _set_pose(angles: Vector3) -> void:
	_stop_pose()
	pivot.position = Vector3.ZERO
	pivot.rotation = angles


func _stop_pose() -> void:
	if pose:
		pose.kill()


func _on_hitbox_landed() -> void:
	wear(1)


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "spin" and spins_left > 0:
		spins_left -= 1
		animation.play("spin")
	else:
		rest()
