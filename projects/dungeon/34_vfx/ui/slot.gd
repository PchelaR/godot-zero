class_name Slot
extends Button

var item: ItemData
var equipped: bool = false

@onready var wear: ProgressBar = $Wear
@onready var count: Label = $Count


func show_item(new_item: ItemData, worn: bool) -> void:
	item = new_item
	equipped = worn
	icon = item.icon
	theme_type_variation = &"SlotWorn" if worn else &"Slot"
	wear.visible = item is WeaponData or item is ShieldData
	wear.value = 100.0 * item.durability / item.max_durability
	count.text = ""


func show_count(texture: Texture2D, amount: int) -> void:
	clear()
	icon = texture
	count.text = "×%d" % amount


func clear() -> void:
	item = null
	equipped = false
	icon = null
	theme_type_variation = &"Slot"
	wear.visible = false
	count.text = ""
