extends Node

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


func _key(node: Node) -> String:
	return "%s:%s" % [get_tree().current_scene.scene_file_path, node.get_path()]
