extends CanvasLayer

@export var equipment: Equipment
@export var bow: Bow
@export var arrow_icon: Texture2D

var slots: Array[Slot] = []
var mouse_before: Input.MouseMode = Input.MOUSE_MODE_VISIBLE

@onready var screen: Control = $Screen
@onready var tabs: TabBar = $Screen/Tabs
@onready var grid: GridContainer = $Screen/Slots
@onready var arrows: Slot = $Screen/Slots/Arrows
@onready var title: Label = $Screen/Details/Rows/Title
@onready var stats: Label = $Screen/Details/Rows/Stats
@onready var description: Label = $Screen/Details/Rows/Description
@onready var action_row: Control = $Screen/Details/Rows/Action
@onready var action: Label = $Screen/Details/Rows/Action/Text


func _ready() -> void:
	screen.visible = false
	tabs.tab_changed.connect(_on_tabs_tab_changed)
	for child: Node in grid.get_children():
		var slot: Slot = child as Slot
		slot.focus_entered.connect(_show_details.bind(slot))
		slot.mouse_entered.connect(slot.grab_focus)
		slot.pressed.connect(_use.bind(slot))
		if slot != arrows:
			slots.append(slot)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		_toggle()
	elif not screen.visible:
		return
	elif event.is_action_pressed("ui_cancel"):
		_toggle()
	elif event.is_action_pressed("move_right"):
		_step(1)
	elif event.is_action_pressed("move_left"):
		_step(-1)
	elif event.is_action_pressed("use"):
		_use(get_viewport().gui_get_focus_owner() as Slot)
	else:
		return
	get_viewport().set_input_as_handled()


func _toggle() -> void:
	screen.visible = not screen.visible
	get_tree().paused = screen.visible
	if screen.visible:
		mouse_before = Input.mouse_mode
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_refresh(0)
	else:
		Input.mouse_mode = mouse_before


func _refresh(focus_index: int) -> void:
	for slot: Slot in slots:
		slot.clear()
	arrows.visible = tabs.current_tab == 2
	match tabs.current_tab:
		0:
			_fill(equipment.items, null if equipment.items.is_empty() else equipment.items[equipment.index])
		1:
			_fill(equipment.shields, equipment.shield_data)
		2:
			_fill(bow.bows, bow.data)
			arrows.show_count(arrow_icon, bow.arrows)
		3:
			_fill(equipment.armor, equipment.helmet)
	var shown: Array[Slot] = _shown_slots()
	var slot: Slot = shown[focus_index] if focus_index >= 0 else shown.back()
	slot.grab_focus()
	_show_details(slot)


func _fill(list: Array, worn: ItemData) -> void:
	for index: int in mini(list.size(), slots.size()):
		slots[index].show_item(list[index], list[index] == worn)


func _shown_slots() -> Array[Slot]:
	var shown: Array[Slot] = slots.duplicate()
	if arrows.visible:
		shown.append(arrows)
	return shown


func _step(direction: int) -> void:
	var shown: Array[Slot] = _shown_slots()
	var index: int = shown.find(get_viewport().gui_get_focus_owner() as Slot) + direction
	if index >= 0 and index < shown.size():
		shown[index].grab_focus()
		return
	tabs.current_tab = wrapi(tabs.current_tab + direction, 0, tabs.tab_count)
	if direction < 0:
		_refresh(-1)


func _use(slot: Slot) -> void:
	if slot == null or slot.item == null:
		return
	match tabs.current_tab:
		0:
			equipment.equip(equipment.items.find(slot.item))
		1:
			equipment.set_shield(slot.item as ShieldData)
		2:
			bow.equip(slot.item as BowData)
		3:
			equipment.toggle_helmet(slot.item as ArmorData)
	_refresh(slots.find(slot))


func _show_details(slot: Slot) -> void:
	if slot == arrows:
		_describe("Стрелы", "В колчане: %d" % bow.arrows, "Связки стрел лежат в сундуках.", "")
	elif slot.item == null:
		_describe("Пусто", "", "Свободная ячейка: сюда ляжет новая находка.", "")
	else:
		_describe(slot.item.title, _stats(slot.item), slot.item.description, _action(slot))


func _describe(header: String, numbers: String, text: String, verb: String) -> void:
	title.text = header
	stats.text = numbers
	stats.visible = not numbers.is_empty()
	description.text = text
	action.text = verb
	action_row.visible = not verb.is_empty()


func _stats(item: ItemData) -> String:
	if item is WeaponData:
		var weapon: WeaponData = item as WeaponData
		var text: String = "Урон %d · прочность %d/%d" % [weapon.damage, weapon.durability, weapon.max_durability]
		return text + " · двуручное" if weapon.two_handed else text
	if item is BowData:
		var bow_data: BowData = item as BowData
		return "Урон %d · натяжение %.1f с" % [bow_data.damage, bow_data.draw_time]
	if item is ArmorData:
		return "Сердца: +%d" % (item as ArmorData).hearts
	var durability: String = "Прочность %d/%d" % [item.durability, item.max_durability]
	if item == equipment.shield_data and equipment.two_handed():
		return durability + " · убран: оружие двуручное"
	return durability


func _action(slot: Slot) -> String:
	if slot.item is ArmorData:
		return "Снять" if slot.equipped else "Надеть"
	return "" if slot.equipped else "Взять"


func _on_tabs_tab_changed(_tab: int) -> void:
	_refresh(0)
