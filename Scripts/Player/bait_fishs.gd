extends Node2D
class_name BaitFishs


class FishInfo:
	var fish_name: String
	var points: float
	var peso: float
	var is_shiny: bool
	var sprite: AnimatedSprite2D = null
	
	func _init(p_name: String, p_points: float, p_peso: float, p_is_shiny: bool, p_sprite: AnimatedSprite2D = null):
		fish_name = p_name
		points = p_points
		peso = p_peso
		is_shiny = p_is_shiny
		sprite = p_sprite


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


func add_fish(fish_name: String, fish_peso: float, fish_points: float, is_shiny: bool = false) -> void:
	var fish_sprite = update_fishs(fish_name, is_shiny)
	
	var fish_info = FishInfo.new(
		fish_name,
		fish_points,
		fish_peso,
		is_shiny,
		fish_sprite
	)
	
	caught_fishs.append(fish_info)


func update_fishs(fish_name: String, is_shiny: bool = false) -> AnimatedSprite2D:
	match fish_name:
		"blue":
			has_blue_fishs += 1
			if blue_fish_list.size() < has_blue_fishs: return null

			var target_sprite = blue_fish_list[has_blue_fishs - 1]
			target_sprite.visible = true
			target_sprite.play("shiny" if is_shiny else "default")
			return target_sprite

		"red":
			has_red_fishs += 1
			if red_fish_list.size() < has_red_fishs: return null

			var target_sprite = red_fish_list[has_red_fishs - 1]
			target_sprite.visible = true
			target_sprite.play("shiny" if is_shiny else "default")
			return target_sprite

		"golden":
			has_golden_fishs += 1
			if golden_fish_list.size() < has_golden_fishs: return null
	
			var target_sprite = golden_fish_list[has_golden_fishs - 1]
			target_sprite.visible = true
			target_sprite.play("shiny" if is_shiny else "default")
			return target_sprite
	
		"treasure":
			treasure_sprite.visible = true
	
	return null


func sell_fish() -> void:
	if caught_fishs.is_empty():
		return
	
	var fish_info: FishInfo = caught_fishs.pop_back()
	var fish_sprite = fish_info.sprite
	
	if fish_sprite == null:
		return
	
	bait.peso = max(1, bait.peso - fish_info.peso)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_IN)
	
	tween.tween_property(fish_sprite, "global_position", bait.player.player_head.global_position, 0.35)
	
	await tween.finished
	
	fish_sprite.visible = false
	bait.player.add_points(fish_info.points)
	bait.player.collect_fish_anim()


func reset_fishs() -> void:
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

	caught_fishs.clear()
