extends CanvasLayer

@export var equipment: Equipment
@export var health: Health
@export var dodge: Dodge
@export var dodge_color: Color = Color("#c8a6dc")
@export var full_color: Color = Color("#e8552f")
@export var empty_color: Color = Color("#7d6a5a")
@export var reach: Area3D
@export var hero: Hero

var shown_health: int = -1

@onready var hearts: HBoxContainer = $Margin/Rows/Hearts
@onready var dodges: HBoxContainer = $Margin/Rows/Dodges
@onready var weapon_label: Label = $Margin/Rows/Weapon
@onready var shield_label: Label = $Margin/Rows/Shield
@onready var message: Label = $Margin/Rows/Message
@onready var message_timer: Timer = $MessageTimer
@onready var flash: ColorRect = $Flash
@onready var prompt: Label = $Prompt


func _ready() -> void:
	equipment.changed.connect(_on_equipment_changed)
	equipment.weapon_broken.connect(_on_weapon_broken)
	_on_equipment_changed()
	health.changed.connect(_on_health_changed)
	_on_health_changed(health.current, health.maximum)
	dodge.changed.connect(_on_dodge_changed)
	_on_dodge_changed(dodge.charges)


func _process(_delta: float) -> void:
	var touch: bool = DisplayServer.is_touchscreen_available()
	var text: String = hero.action_hint(touch)
	if text.is_empty() and not hero.bow.aiming:
		for area: Area3D in reach.get_overlapping_areas():
			var target: Interactable = area as Interactable
			if target:
				text = "%s — %s" % ["Д" if touch else "E", target.prompt]
				break
	prompt.text = text
	prompt.visible = not text.is_empty() and not get_tree().paused


func _on_health_changed(current: int, maximum: int) -> void:
	while hearts.get_child_count() < maximum:
		var heart: HeartIcon = HeartIcon.new()
		heart.full_color = full_color
		heart.empty_color = empty_color
		hearts.add_child(heart)
	while hearts.get_child_count() > maximum:
		var extra: Node = hearts.get_child(hearts.get_child_count() - 1)
		hearts.remove_child(extra)
		extra.queue_free()
	for index: int in maximum:
		var heart: HeartIcon = hearts.get_child(index)
		heart.full = index < current
		if shown_health >= 0 and index >= mini(current, shown_health) and index < maxi(current, shown_health):
			heart.pop(current < shown_health)
	if shown_health >= 0 and current < shown_health:
		_flash_screen()
	shown_health = current


func _flash_screen() -> void:
	var material: ShaderMaterial = flash.material
	material.set_shader_parameter("strength", 0.5)
	create_tween().tween_property(material, "shader_parameter/strength", 0.0, 0.5)


func _on_dodge_changed(charges: int) -> void:
	for child: Node in dodges.get_children():
		child.queue_free()
	for index: int in dodge.max_charges:
		var mark: ColorRect = ColorRect.new()
		mark.custom_minimum_size = Vector2(14, 14)
		mark.color = dodge_color if index < charges else empty_color
		dodges.add_child(mark)


func _on_equipment_changed() -> void:
	var parts: PackedStringArray = []
	for index: int in equipment.items.size():
		var data: WeaponData = equipment.items[index]
		var text: String = "%s %d/%d" % [data.title, data.durability, data.max_durability]
		parts.append("[%s]" % text if index == equipment.index else text)
	weapon_label.text = "Без оружия" if parts.is_empty() else "  ".join(parts)
	var shield: ShieldData = equipment.shield_data
	if shield == null:
		shield_label.text = "Без щита"
	elif equipment.two_handed():
		shield_label.text = "%s — не в руке: оружие двуручное" % shield.title
	else:
		shield_label.text = "%s %d/%d" % [shield.title, shield.durability, shield.max_durability]


func _on_weapon_broken(data: ItemData) -> void:
	message.text = "%s сломался" % data.title
	message_timer.start()


func _on_message_timer_timeout() -> void:
	message.text = ""
