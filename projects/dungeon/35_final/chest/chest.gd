extends StaticBody3D

@export var item: ItemData

var opened: bool = false

@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var glint: CPUParticles3D = $Glint


func _ready() -> void:
	if GameState.is_opened(self):
		opened = true
		glint.emitting = false
		$Interactable.monitorable = false
		animation.play("open")
		animation.seek(animation.current_animation_length, true)


func _on_interactable_used(hero: Hero) -> void:
	if opened:
		return
	var copy: ItemData = item.make_copy()
	var added: bool = _give(hero, copy)
	get_tree().call_group("found_dialog", "open", copy, added)
	if added:
		opened = true
		glint.emitting = false
		GameState.mark_opened(self)
		$Interactable.set_deferred("monitorable", false)
		animation.play("open")


func _give(hero: Hero, copy: ItemData) -> bool:
	if copy is ShieldData:
		return hero.equipment.add_shield(copy as ShieldData)
	if copy is ArmorData:
		return hero.equipment.add_armor(copy as ArmorData)
	if copy is BowData:
		return hero.bow.add_bow(copy as BowData)
	if copy is ArrowBundle:
		hero.bow.add_arrows((copy as ArrowBundle).count)
		return true
	return hero.equipment.add(copy as WeaponData)
