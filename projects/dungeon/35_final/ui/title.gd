extends Control

@export_file("*.tscn") var first_scene: String

@onready var resume: Button = $Center/Rows/Menu/Buttons/Continue
@onready var start: Button = $Center/Rows/Menu/Buttons/NewGame


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	resume.visible = GameState.has_save()
	resume.pressed.connect(GameState.load_game)
	start.pressed.connect(GameState.new_game.bind(first_scene))
	(resume if resume.visible else start).grab_focus()
