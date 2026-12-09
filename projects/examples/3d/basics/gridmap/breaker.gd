extends Node3D

const CRATE: int = 3

@export var reach: float = 1.6

@onready var map: GridMap = $Map
@onready var hero: Hero3D = $Hero


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("attack"):
		return
	var front: Vector3 = hero.global_position - hero.model.global_basis.z * reach
	var cell: Vector3i = map.local_to_map(map.to_local(front))
	if map.get_cell_item(cell) == CRATE:
		map.set_cell_item(cell, GridMap.INVALID_CELL_ITEM)
