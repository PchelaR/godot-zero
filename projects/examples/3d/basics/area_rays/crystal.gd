extends Area3D

@export var spin_speed: float = 2.0


func _process(delta: float) -> void:
	rotate_y(spin_speed * delta)


func _on_body_entered(body: Node3D) -> void:
	if body is Hero3D:
		queue_free()
