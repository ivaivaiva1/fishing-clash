extends Node2D

@onready var sprite:= %Sprite

@export var pulse_frequency: float = 5
@export var pulse_size: float = 0.05

var original_scale: Vector2

func _ready():
	original_scale = sprite.scale

func _process(_delta):
	var dif = sin(Time.get_ticks_msec() * pulse_frequency / 1000.0) * pulse_size
	
	sprite.scale.y = original_scale.y + dif
	sprite.scale.x = original_scale.x - dif
