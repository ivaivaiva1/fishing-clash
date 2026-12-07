extends Sprite2D

var X_inicial = 320
var X_limite = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	X_inicial = global_position.x
	X_limite = X_inicial - 320


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position.x -= 0.1
	if global_position.x < X_limite:
		global_position.x = X_inicial
	pass
