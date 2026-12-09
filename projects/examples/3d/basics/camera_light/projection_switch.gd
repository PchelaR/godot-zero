extends Camera3D


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		if projection == PROJECTION_PERSPECTIVE:
			projection = PROJECTION_ORTHOGONAL
		else:
			projection = PROJECTION_PERSPECTIVE
