extends Node2D
class_name BaitFishs


class FishInfo:
	var fish_name: String
	var points: float
	var is_shiny: bool
	
	func _init(p_name: String, p_points: float, p_is_shiny: bool):
		fish_name = p_name
		points = p_points
		is_shiny = p_is_shiny


@onready var bait: Bait
@export var blue_fish_list: Array[AnimatedSprite2D] 
@export var red_fish_list: Array[AnimatedSprite2D] 
@export var golden_fish_list: Array[AnimatedSprite2D]
@onready var treasure_sprite: AnimatedSprite2D = %treasure_sprite 

var caught_fishs: Array[FishInfo] = []

var has_blue_fishs = 0
var has_red_fishs = 0
var has_golden_fishs = 0


func start(new_bait: Bait) -> void:
	bait = new_bait


func update_fishs(fish_name: String, is_shiny: bool = false):
	match fish_name:
		"blue":
			has_blue_fishs += 1
			if(blue_fish_list.size() < has_blue_fishs): return
			var target_sprite = blue_fish_list[has_blue_fishs - 1]
			target_sprite.visible = true
			if !is_shiny:
				target_sprite.play("default")
			else:
				target_sprite.play("shiny")
		"red":
			has_red_fishs += 1
			if(red_fish_list.size() < has_red_fishs): return
			var target_sprite = red_fish_list[has_red_fishs - 1]
			target_sprite.visible = true
			if !is_shiny:
				target_sprite.play("default")
			else:
				target_sprite.play("shiny")
		"golden":
			has_golden_fishs += 1
			if(golden_fish_list.size() < has_golden_fishs): return
			var target_sprite = golden_fish_list[has_golden_fishs - 1]
			target_sprite.visible = true
			if !is_shiny:
				target_sprite.play("default")
			else:
				target_sprite.play("shiny")
		"treasure":
			treasure_sprite.visible = true
		_:
			pass


func reset_fishs():
	for fish in blue_fish_list:
		fish.visible = false
	for fish in red_fish_list:
		fish.visible = false
	for fish in golden_fish_list:
		fish.visible = false
	treasure_sprite.visible = false
	has_blue_fishs = 0
	has_red_fishs = 0
	has_golden_fishs = 0
