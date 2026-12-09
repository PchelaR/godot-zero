extends Node3D

@onready var buttons: HBoxContainer = $Interface/Buttons
@onready var sun: DirectionalLight3D = $Sun


func _ready() -> void:
	for button: Button in buttons.get_children():
		button.pressed.connect(set_mode.bind(button.name))
	set_mode("Rough")


func set_mode(mode: String) -> void:
	var size: int = 4096
	var distance: float = 20.0
	var quality := RenderingServer.SHADOW_QUALITY_HARD
	match mode:
		"Rough":
			size = 1024
			distance = 100.0
		"Smooth":
			quality = RenderingServer.SHADOW_QUALITY_SOFT_HIGH
	RenderingServer.directional_shadow_atlas_set_size(size, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(quality)
	sun.directional_shadow_max_distance = distance
	for button: Button in buttons.get_children():
		button.disabled = button.name == mode
