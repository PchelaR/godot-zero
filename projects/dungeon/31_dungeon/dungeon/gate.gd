extends StaticBody3D

@export var guards: StringName = &""

var opened: bool = false


func _physics_process(_delta: float) -> void:
	if opened or guards.is_empty():
		return
	if get_tree().get_nodes_in_group(guards).is_empty():
		open()


func open() -> void:
	opened = true
	$Shape.set_deferred("disabled", true)
	create_tween().tween_property(self, "position:y", -3.2, 1.2).set_trans(Tween.TRANS_SINE)
	get_tree().call_group("impact", "shake", 0.3)
