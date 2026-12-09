extends StaticBody3D

@onready var model: Node3D = $Model


func _on_hurtbox_hit(_from: Vector3) -> void:
	model.rotation.z = 0.35
	var tween: Tween = create_tween()
	tween.tween_property(model, "rotation:z", 0.0, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
