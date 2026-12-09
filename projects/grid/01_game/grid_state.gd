extends RefCounted

const LEVELS: Array[Dictionary] = [
	{"title": "Первая линия", "rows": ["......", "S...T.", "......", "......"], "stock": [3, 0, 0]},
	{"title": "Два здания", "rows": ["..T...", "......", "S....T", "......"], "stock": [4, 0, 1]},
	{"title": "Обход", "rows": ["...T..", "......", "S.##.T", "......"], "stock": [2, 3, 1]},
]
const DIRECTIONS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const PORTS: Array[int] = [0b1010, 0b0011, 0b1011]

var size: Vector2i
var generator: Vector2i
var walls: Array[Vector2i] = []
var targets: Array[Vector2i] = []
var stock: Array[int] = []
var pieces: Dictionary[Vector2i, Vector2i] = {}
var powered: Dictionary[Vector2i, bool] = {}
var history: Array[Vector4i] = []


func load_level(index: int) -> void:
	walls.clear()
	targets.clear()
	pieces.clear()
	history.clear()
	stock.assign(LEVELS[index]["stock"])
	var rows: Array = LEVELS[index]["rows"]
	size = Vector2i(rows[0].length(), rows.size())
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			match rows[y][x]:
				"S":
					generator = cell
				"T":
					targets.append(cell)
				"#":
					walls.append(cell)
	update_power()


func contains(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, size).has_point(cell)


func is_empty(cell: Vector2i) -> bool:
	return (
		contains(cell) and cell != generator and not targets.has(cell) and not walls.has(cell) and not pieces.has(cell)
	)


func place(cell: Vector2i, kind: int, turns: int) -> bool:
	if is_complete() or not is_empty(cell) or stock[kind] == 0:
		return false
	pieces[cell] = Vector2i(kind, turns)
	history.append(Vector4i(cell.x, cell.y, kind, -1))
	stock[kind] -= 1
	update_power()
	return true


func rotate_piece(cell: Vector2i) -> void:
	var piece: Vector2i = pieces[cell]
	history.append(Vector4i(cell.x, cell.y, piece.x, piece.y))
	pieces[cell] = Vector2i(piece.x, (piece.y + 1) % 4)
	update_power()


func undo() -> Vector2i:
	var move: Vector4i = history.pop_back()
	var cell := Vector2i(move.x, move.y)
	if move.w == -1:
		pieces.erase(cell)
		stock[move.z] += 1
	else:
		pieces[cell] = Vector2i(move.z, move.w)
	update_power()
	return cell


func ports_for(kind: int, turns: int) -> int:
	var ports: int = PORTS[kind]
	return ((ports << turns) | (ports >> (4 - turns))) & 0b1111


func ports_at(cell: Vector2i) -> int:
	if cell == generator or targets.has(cell):
		return 0b1111
	if pieces.has(cell):
		var piece: Vector2i = pieces[cell]
		return ports_for(piece.x, piece.y)
	return 0


func update_power() -> void:
	powered.clear()
	powered[generator] = true
	var queue: Array[Vector2i] = [generator]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		var ports: int = ports_at(cell)
		for side: int in DIRECTIONS.size():
			if (ports & (1 << side)) == 0:
				continue
			var neighbor: Vector2i = cell + DIRECTIONS[side]
			var facing: int = 1 << ((side + 2) % 4)
			if powered.has(neighbor) or (ports_at(neighbor) & facing) == 0:
				continue
			powered[neighbor] = true
			if not targets.has(neighbor):
				queue.append(neighbor)


func is_complete() -> bool:
	for target: Vector2i in targets:
		if not powered.has(target):
			return false
	return true
