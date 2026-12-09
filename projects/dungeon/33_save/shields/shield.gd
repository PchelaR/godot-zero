class_name Shield
extends Node3D

var raised: bool = false
var stowed: bool = false
var pose: Tween

@onready var board: Node3D = $Board


func raise(on: bool) -> void:
	raised = on
	_move()


func stow(on: bool) -> void:
	stowed = on
	_move()


func _move() -> void:
	var goal: Transform3D = Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(-0.5, 0.0, 0.0))
	if raised:
		goal = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -0.55))
	elif stowed:
		goal = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.1, 0.45))
	if pose:
		pose.kill()
	pose = create_tween()
	pose.tween_property(board, "transform", goal, 0.12).set_trans(Tween.TRANS_SINE)
