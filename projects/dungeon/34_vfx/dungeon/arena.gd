extends Area3D

@export var boss: Boss
@export var gate: Node3D
@export var reward: Node3D
@export var exit: ExitLight

var started: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if GameState.is_opened(self):
		started = true
		boss.queue_free()
		exit.open.call_deferred()
		return
	reward.hide()
	reward.process_mode = Node.PROCESS_MODE_DISABLED
	boss.defeated.connect(_on_boss_defeated)


func _on_body_entered(body: Node3D) -> void:
	if started or not body is Hero:
		return
	started = true
	gate.close()
	boss.wake()


func _on_boss_defeated() -> void:
	GameState.mark_opened(self)
	gate.open()
	reward.show()
	reward.process_mode = Node.PROCESS_MODE_INHERIT
	get_tree().call_group("boss_bar", "finish")
	exit.open()
