extends Sprite2D

var X_inicial = 320
var X_limite = 0

func _ready() -> void:
	X_inicial = global_position.x
	X_limite = X_inicial + 320


func _process(delta: float) -> void:
	global_position.x += 0.1

	if global_position.x > X_limite:
		global_position.x = X_inicial
