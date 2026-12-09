extends Node3D

@onready var buttons: HBoxContainer = $Interface/Buttons


func _ready() -> void:
	for button: Button in buttons.get_children():
		button.pressed.connect(set_mode.bind(button.name))
	set_mode("Off")


func set_mode(mode: String) -> void:
	var viewport: Viewport = get_viewport()
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	viewport.scaling_3d_scale = 1.0
	match mode:
		"Msaa":
			viewport.msaa_3d = Viewport.MSAA_4X
		"Ssaa":
			viewport.scaling_3d_scale = 2.0
	for button: Button in buttons.get_children():
		button.disabled = button.name == mode
