extends Camera3D

@export var distance: float = 5.0
@export var speed: float = 0.25

var start: Vector3


func _ready() -> void:
	start = position


func _process(_delta: float) -> void:
	var time: float = Time.get_ticks_msec() / 1000.0
	position.x = start.x + sin(time * speed) * distance
