extends Node3D

@export var target: Node3D
@export var mouse_sensitivity: float = 0.004
@export var touch_sensitivity: float = 0.008
@export var min_pitch: float = -1.2
@export var max_pitch: float = 0.4
@export var smoothing: float = 12.0
@export var lock_on: LockOn
@export var lock_turn_speed: float = 8.0
@export var lock_pitch: float = -0.3

var yaw: float = 0.0
var pitch: float = -0.35


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_turn(motion.relative * mouse_sensitivity)
	var drag: InputEventScreenDrag = event as InputEventScreenDrag
	if drag:
		_turn(drag.relative * touch_sensitivity)


func _physics_process(delta: float) -> void:
	var goal: Vector3 = target.global_position + Vector3.UP * 0.6
	global_position = global_position.lerp(goal, 1.0 - exp(-smoothing * delta))
	if is_instance_valid(lock_on.target):
		var to_target: Vector3 = lock_on.target.global_position - target.global_position
		var weight: float = 1.0 - exp(-lock_turn_speed * delta)
		yaw = lerp_angle(yaw, atan2(-to_target.x, -to_target.z), weight)
		pitch = lerpf(pitch, lock_pitch, weight)
	rotation = Vector3(pitch, yaw, 0.0)


func _turn(amount: Vector2) -> void:
	yaw -= amount.x
	pitch = clampf(pitch - amount.y, min_pitch, max_pitch)
