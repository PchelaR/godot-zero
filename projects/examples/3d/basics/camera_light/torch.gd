extends OmniLight3D

@export var base_energy: float = 2.0
@export var flicker: float = 0.5
@export var smoothing: float = 0.15


func _process(_delta: float) -> void:
	var target: float = base_energy + randf_range(-flicker, flicker)
	light_energy = lerpf(light_energy, target, smoothing)
