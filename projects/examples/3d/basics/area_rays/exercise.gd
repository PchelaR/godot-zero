extends Area3D

@export var bounce_speed: float = 11.0


func _on_body_entered(body: Node3D) -> void:
	var character: CharacterBody3D = body as CharacterBody3D
	if character:
		character.velocity.y = bounce_speed
