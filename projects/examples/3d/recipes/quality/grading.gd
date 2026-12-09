extends Node3D

@onready var buttons: HBoxContainer = $Interface/Buttons
@onready var grading: ColorRect = $Interface/Grading


func _ready() -> void:
	for button: Button in buttons.get_children():
		button.pressed.connect(set_mode.bind(button.name))
	set_mode("On")


func set_mode(mode: String) -> void:
	grading.visible = mode == "On"
	for button: Button in buttons.get_children():
		button.disabled = button.name == mode
