extends DirectionalLight3D

@export var day_length: float = 12.0


func _process(delta: float) -> void:
	rotate_x(TAU / day_length * delta)
