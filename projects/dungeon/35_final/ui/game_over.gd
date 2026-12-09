extends CanvasLayer

@export_file("*.tscn") var retry_scene: String
@export var retry_spawn: StringName = &""

@onready var screen: Control = $Screen
@onready var restart: Button = $Screen/Center/Rows/Restart


func _ready() -> void:
	screen.visible = false
	restart.pressed.connect(_on_restart_pressed)


func open() -> void:
	screen.visible = true
	screen.modulate.a = 0.0
	create_tween().tween_property(screen, "modulate:a", 1.0, 0.8)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	restart.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if screen.visible and event.is_action_pressed("use"):
		_on_restart_pressed()


func _on_restart_pressed() -> void:
	var hero: Hero = get_tree().get_first_node_in_group("hero") as Hero
	if retry_scene.is_empty():
		GameState.retry(hero, get_tree().current_scene.scene_file_path, GameState.spawn)
	else:
		GameState.retry(hero, retry_scene, retry_spawn)
