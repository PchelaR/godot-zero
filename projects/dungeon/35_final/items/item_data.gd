class_name ItemData
extends Resource

@export var title: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var max_durability: int = 10
@export var scene: PackedScene
@export_storage var durability: int = 0
@export_storage var source: String = ""


func make_copy() -> ItemData:
	var copy: ItemData = duplicate() as ItemData
	copy.durability = max_durability
	if copy.source.is_empty():
		copy.source = resource_path
	return copy
