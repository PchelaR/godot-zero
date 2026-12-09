extends Node3D

const State = preload("res://grid_state.gd")
const Board = preload("res://board.gd")
const NO_CELL: Vector2i = Vector2i(-1, -1)
const PIECE_NAMES: Array[String] = ["Прямой", "Угол", "Тройник"]
const SYMBOLS: Array[String] = ["", "", "", "└", "", "│", "┌", "├", "", "┘", "─", "┴", "┐", "┤", "┬"]

var state: State = State.new()
var level: int = 0
var kind: int = 0
var turns: int = 0
var selected: Vector2i = NO_CELL
var hovered: Vector2i = NO_CELL

@onready var board: Board = $Board
@onready var camera: Camera3D = $Camera
@onready var title: Label = $UI/Title
@onready var status: Label = $UI/Status
@onready var controls: HBoxContainer = $UI/Panel/Margin/Controls
@onready var palette: Array[Button] = [
	$UI/Panel/Margin/Controls/Straight, $UI/Panel/Margin/Controls/Corner, $UI/Panel/Margin/Controls/Branch
]
@onready var rotate_button: Button = $UI/Panel/Margin/Controls/Rotate
@onready var undo_button: Button = $UI/Panel/Margin/Controls/Undo
@onready var next_button: Button = $UI/Panel/Margin/Controls/Next


func _ready() -> void:
	camera.look_at(Vector3(0, 0, 0.22))
	for index: int in palette.size():
		palette[index].pressed.connect(select_kind.bind(index))
	rotate_button.pressed.connect(rotate_cable)
	undo_button.pressed.connect(undo)
	controls.get_node("Reset").pressed.connect(restart)
	next_button.pressed.connect(next_level)
	load_level(0)


func _unhandled_input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseMotion:
		var cell: Vector2i = pick_cell(event.position)
		if cell != hovered:
			hovered = cell
			refresh_preview()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		use_cell(pick_cell(event.position))
	if event is InputEventScreenTouch and event.pressed:
		use_cell(pick_cell(event.position))
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_R:
				rotate_cable()
			KEY_Z:
				undo()
			KEY_1, KEY_2, KEY_3:
				select_kind(event.physical_keycode - KEY_1)


func pick_cell(screen_point: Vector2) -> Vector2i:
	var origin: Vector3 = camera.project_ray_origin(screen_point)
	var direction: Vector3 = camera.project_ray_normal(screen_point)
	var hit: Variant = Plane(Vector3.UP, 0.0).intersects_ray(origin, direction)
	return board.world_to_cell(hit) if hit != null else NO_CELL


func load_level(index: int) -> void:
	level = index
	state.load_level(level)
	kind = 0
	turns = 0
	selected = NO_CELL
	hovered = NO_CELL
	board.build(state)
	title.text = "%d / %d   ·   %s" % [level + 1, State.LEVELS.size(), State.LEVELS[level]["title"]]
	refresh()


func restart() -> void:
	load_level(level)


func select_kind(index: int) -> void:
	if state.stock[index] == 0 or state.is_complete():
		return
	kind = index
	selected = NO_CELL
	turns = 0
	refresh_controls()
	refresh_preview()


func use_cell(cell: Vector2i) -> void:
	if state.is_complete():
		return
	if state.pieces.has(cell):
		selected = cell
	elif state.place(cell, kind, turns):
		selected = NO_CELL
	else:
		return
	refresh()


func rotate_cable() -> void:
	if state.is_complete():
		return
	if state.pieces.has(selected):
		state.rotate_piece(selected)
		refresh()
	else:
		turns = (turns + 1) % 4
		refresh_preview()
		refresh_controls()


func undo() -> void:
	if state.history.is_empty():
		return
	state.undo()
	selected = NO_CELL
	refresh()


func next_level() -> void:
	if state.is_complete():
		load_level((level + 1) % State.LEVELS.size())


func refresh() -> void:
	board.draw_equipment()
	refresh_controls()
	refresh_preview()


func refresh_controls() -> void:
	var complete: bool = state.is_complete()
	for index: int in palette.size():
		var button: Button = palette[index]
		button.text = "%s · %d" % [PIECE_NAMES[index], state.stock[index]]
		button.disabled = state.stock[index] == 0 or complete
		button.set_pressed_no_signal(selected == NO_CELL and index == kind and not button.disabled)
	rotate_button.disabled = complete or (selected == NO_CELL and state.stock[kind] == 0)
	undo_button.disabled = state.history.is_empty()
	next_button.visible = complete
	next_button.text = "Сначала" if level == State.LEVELS.size() - 1 else "Дальше"
	var connected: int = 0
	for target: Vector2i in state.targets:
		connected += int(state.powered.has(target))
	var detail: String = SYMBOLS[state.ports_for(kind, turns)]
	if state.pieces.has(selected):
		detail = SYMBOLS[state.ports_at(selected)]
	var message: String = "Деталь  %s" % detail
	if complete:
		message = "Все здания подключены"
	elif state.stock[kind] == 0 and selected == NO_CELL:
		message = "Выбери другую деталь или отмени ход"
	status.text = "С питанием  %d / %d   ·   %s" % [connected, state.targets.size(), message]


func refresh_preview() -> void:
	var available: bool = not state.is_complete() and state.stock[kind] > 0 and state.is_empty(hovered)
	var ports: int = state.ports_for(kind, turns) if available else 0
	var cell: Vector2i = selected if selected != NO_CELL else hovered
	board.draw_preview(cell, ports if selected == NO_CELL else 0, selected != NO_CELL or available)
