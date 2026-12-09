extends CanvasLayer

@export var equipment: Equipment

@onready var weapon_label: Label = $Margin/Rows/Weapon
@onready var message: Label = $Margin/Rows/Message
@onready var message_timer: Timer = $MessageTimer


func _ready() -> void:
	equipment.changed.connect(_on_equipment_changed)
	equipment.weapon_broken.connect(_on_weapon_broken)
	_on_equipment_changed()


func _on_equipment_changed() -> void:
	var parts: PackedStringArray = []
	for index: int in equipment.items.size():
		var data: WeaponData = equipment.items[index]
		var text: String = "%s %d/%d" % [data.title, data.durability, data.max_durability]
		parts.append("[%s]" % text if index == equipment.index else text)
	weapon_label.text = "Без оружия" if parts.is_empty() else "  ".join(parts)


func _on_weapon_broken(data: WeaponData) -> void:
	message.text = "%s сломался" % data.title
	message_timer.start()


func _on_message_timer_timeout() -> void:
	message.text = ""
