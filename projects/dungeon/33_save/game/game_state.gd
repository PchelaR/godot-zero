extends Node

const SAVE_PATH: String = "user://save.json"

var spawn: StringName = &""
var hero_state: Dictionary = {}
var opened: Dictionary = {}
var fade: ColorRect = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	fade = ColorRect.new()
	fade.color = Color.BLACK
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.modulate.a = 0.0
	layer.add_child(fade)


func travel(hero: Hero, scene: String, spawn_name: StringName) -> void:
	hero_state = hero.save_state()
	spawn = spawn_name
	save_game(scene)
	get_tree().paused = true
	var tween: Tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, 0.4)
	await tween.finished
	get_tree().paused = false
	get_tree().change_scene_to_file(scene)


func retry(hero: Hero, scene: String, spawn_name: StringName) -> void:
	hero.health.current = hero.health.maximum
	hero_state = hero.save_state()
	spawn = spawn_name
	save_game(scene)
	get_tree().change_scene_to_file(scene)


func arrive(hero: Hero) -> void:
	if not hero_state.is_empty():
		hero.load_state(hero_state)
	for node: Node in get_tree().get_nodes_in_group("spawns"):
		var marker: Node3D = node as Node3D
		if marker and marker.name == spawn:
			hero.global_position = marker.global_position
			hero.model.rotation.y = marker.rotation.y
			get_tree().call_group.call_deferred("camera_rig", "face", marker.rotation.y)
	create_tween().tween_property(fade, "modulate:a", 0.0, 0.4)


func is_opened(node: Node) -> bool:
	return opened.has(_key(node))


func mark_opened(node: Node) -> void:
	opened[_key(node)] = true
	save_game.call_deferred(get_tree().current_scene.scene_file_path)


func _key(node: Node) -> String:
	return "%s:%s" % [get_tree().current_scene.scene_file_path, node.get_path()]


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game(scene: String) -> void:
	var hero: Hero = get_tree().get_first_node_in_group("hero") as Hero
	if hero and hero.is_inside_tree():
		hero_state = hero.save_state()
	var data: Dictionary = {
		"scene": scene,
		"spawn": String(spawn),
		"opened": opened.keys(),
		"hero": _pack(hero_state),
	}
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "\t"))


func load_game() -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	spawn = StringName(data.spawn)
	opened.clear()
	for key: String in data.opened:
		opened[key] = true
	hero_state = _unpack(data.hero)
	get_tree().change_scene_to_file(data.scene)


func new_game(scene: String) -> void:
	spawn = &""
	opened.clear()
	hero_state = {}
	get_tree().change_scene_to_file(scene)


func _pack(state: Dictionary) -> Dictionary:
	if state.is_empty():
		return {}
	var equipment: Dictionary = state.equipment
	var bow: Dictionary = state.bow
	return {
		"health": state.health,
		"maximum": state.maximum,
		"items": _items(equipment.items),
		"index": equipment.index,
		"shields": _items(equipment.shields),
		"shield": equipment.shields.find(equipment.shield),
		"armor": _items(equipment.armor),
		"helmet": equipment.armor.find(equipment.helmet),
		"bows": _items(bow.bows),
		"bow": bow.bows.find(bow.data),
		"arrows": bow.arrows,
	}


func _unpack(data: Dictionary) -> Dictionary:
	if data.is_empty():
		return {}
	var items: Array[WeaponData] = []
	items.assign(_load_items(data.items))
	var shields: Array[ShieldData] = []
	shields.assign(_load_items(data.shields))
	var armor: Array[ArmorData] = []
	armor.assign(_load_items(data.armor))
	var bows: Array[BowData] = []
	bows.assign(_load_items(data.bows))
	return {
		"health": int(data.health),
		"maximum": int(data.maximum),
		"equipment":
		{
			"items": items,
			"index": int(data.index),
			"shields": shields,
			"shield": shields[int(data.shield)] if data.shield >= 0 else null,
			"armor": armor,
			"helmet": armor[int(data.helmet)] if data.helmet >= 0 else null,
		},
		"bow":
		{
			"bows": bows,
			"data": bows[int(data.bow)] if data.bow >= 0 else null,
			"arrows": int(data.arrows),
		},
	}


func _items(list: Array) -> Array:
	var result: Array = []
	for item: ItemData in list:
		result.append({"source": item.source, "durability": item.durability})
	return result


func _load_items(list: Array) -> Array:
	var result: Array = []
	for entry: Dictionary in list:
		var item: ItemData = (load(entry.source) as ItemData).make_copy()
		item.durability = int(entry.durability)
		result.append(item)
	return result
