extends GridMap

const FLOOR: int = 0
const WALL: int = 1

@export var rows: PackedStringArray = [
	"#########",
	"#.......#",
	"#.###.#.#",
	"#...#.#.#",
	"###.#...#",
	"#.....#.#",
	"#########",
]


func _ready() -> void:
	clear()
	for z: int in rows.size():
		for x: int in rows[z].length():
			set_cell_item(Vector3i(x, -1, z), FLOOR)
			if rows[z][x] == "#":
				set_cell_item(Vector3i(x, 0, z), WALL)
