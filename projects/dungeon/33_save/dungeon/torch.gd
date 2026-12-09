extends Node3D

@export var energy: float = 2.0
@export var flicker: float = 0.5

var time: float = 0.0

@onready var light: OmniLight3D = $Light


func _ready() -> void:
	time = randf() * 10.0


func _process(delta: float) -> void:
	time += delta
	var wave: float = sin(time * 9.0) * 0.5 + sin(time * 23.0 + 1.3) * 0.3 + sin(time * 4.1) * 0.2
	light.light_energy = energy + wave * flicker
