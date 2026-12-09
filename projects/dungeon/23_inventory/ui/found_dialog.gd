extends CanvasLayer

var mouse_before: Input.MouseMode = Input.MOUSE_MODE_VISIBLE

@onready var panel: Control = $Panel
@onready var picture: TextureRect = $Panel/Rows/Picture
@onready var title: Label = $Panel/Rows/Title
@onready var description: Label = $Panel/Rows/Description
@onready var ok: Button = $Panel/Rows/Ok


func _ready() -> void:
	panel.visible = false
	ok.pressed.connect(close)


func open(item: ItemData, added: bool) -> void:
	picture.texture = item.icon
	if added:
		title.text = "Вы нашли: %s" % item.title
		description.text = item.description
	else:
		title.text = "Нет места"
		description.text = "Не взять «%s»: все четыре ячейки заняты." % item.title
	panel.visible = true
	get_tree().paused = true
	mouse_before = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ok.grab_focus()


func close() -> void:
	panel.visible = false
	get_tree().paused = false
	Input.mouse_mode = mouse_before


func _unhandled_input(event: InputEvent) -> void:
	if not panel.visible:
		return
	if event.is_action_pressed("use") or event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
