extends CanvasLayer

@onready var panel: Control = $Panel
@onready var bar: ProgressBar = $Panel/Rows/Bar
@onready var title: Label = $Panel/Rows/Title


func _ready() -> void:
	panel.hide()


func track(boss: Boss) -> void:
	bar.max_value = boss.health.maximum
	bar.value = boss.health.current
	boss.health.changed.connect(_on_health_changed)
	panel.show()


func finish() -> void:
	bar.hide()
	title.text = "Хозяин подземелья повержен!"
	await get_tree().create_timer(3.0).timeout
	panel.hide()


func _on_health_changed(current: int, _maximum: int) -> void:
	create_tween().tween_property(bar, "value", float(current), 0.2)
