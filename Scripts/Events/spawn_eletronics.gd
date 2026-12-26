extends Node2D
class_name SpawnEletronics

var posicoes_x: Array[float] = [74, 172, 270, 368, 466]
const ELETRONIC = preload("uid://bcylen0ukfqwa")
var spawn_y: float = 900
const destino_high: float = 400 
const destino_low: float = 450

func start():
	var dif: float = destino_low - destino_high
	
	for i in posicoes_x.size():
		var is_high := i % 2 == 0
		var destino_y := destino_high if is_high else destino_low
		var new_spawn_y := spawn_y if is_high else spawn_y + dif
		
		var eletronic := ELETRONIC.instantiate()
		eletronic.position = Vector2(posicoes_x[i], new_spawn_y)
		add_child(eletronic)
		
		var eletronic_behaviour := find_eletronic(eletronic)
		if eletronic_behaviour: eletronic_behaviour.start(destino_y)



func find_eletronic(node: Node) -> Eletronic:
	for child in node.get_children():
		if child is Eletronic:
			return child
	return null
