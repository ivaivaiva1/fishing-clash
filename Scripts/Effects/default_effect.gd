extends Node2D
class_name DefaultEffect

var sprite

func start(transparency: float = 1):
	sprite = self
	sprite.modulate.a = transparency
	sprite.play("default")
	#await sprite.animation_finished
	#queue_free()
