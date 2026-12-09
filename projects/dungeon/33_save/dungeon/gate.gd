extends StaticBody3D

@export var guards: StringName = &""
@export var start_open: bool = false

var opened: bool = false
var closed_y: float = 0.0


func _ready() -> void:
	closed_y = position.y
	if start_open:
		opened = true
		position.y = closed_y - 3.2
		$Shape.disabled = true


func _physics_process(_delta: float) -> void:
	if opened or guards.is_empty():
		return
	if get_tree().get_nodes_in_group(guards).is_empty():
		open()


func open() -> void:
	opened = true
	$Shape.set_deferred("disabled", true)
	create_tween().tween_property(self, "position:y", closed_y - 3.2, 1.2).set_trans(Tween.TRANS_SINE)
	get_tree().call_group("impact", "shake", 0.3)


func close() -> void:
	$Shape.set_deferred("disabled", false)
	create_tween().tween_property(self, "position:y", closed_y, 0.5).set_trans(Tween.TRANS_SINE)
	get_tree().call_group("impact", "shake", 0.4)
