extends Node


func _ready() -> void:
	var ports: int = 0b1010
	var top: int = 1 << 0
	var right: int = 1 << 1
	print(ports)
	print((ports & right) != 0)
	ports = ports | top
	print(String.num_int64(ports, 2).pad_zeros(4))
	ports = ports & ~top
	print(String.num_int64(ports, 2).pad_zeros(4))
	print(String.num_int64(ports >> 1, 2).pad_zeros(4))
