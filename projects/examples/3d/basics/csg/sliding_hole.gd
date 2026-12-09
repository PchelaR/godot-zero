extends CSGBox3D

@export var distance: float = 1.5
@export var speed: float = 1.0

var start_x: float = 0.0
var time: float = 0.0


func _ready() -> void:
	start_x = position.x


func _process(delta: float) -> void:
	time += delta
	position.x = start_x + sin(time * speed) * distance
