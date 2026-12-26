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
	setup_fish_areas()
	setup_treasure_area()


func setup_fish_areas() -> void:
	for fish in blue_fish_list + red_fish_list + golden_fish_list:
		for area in fish.find_children("*", "Area2D", false, false):
			area.add_to_group("fish_on_bait")
		
		var sync := sync_hitbox.bind(fish)
		fish.visibility_changed.connect(sync)
		sync.call() 


func sync_hitbox(fish: AnimatedSprite2D) -> void:
	var disabled := not fish.is_visible_in_tree()
	for area in fish.find_children("*", "Area2D", false, false):
		for shape in area.find_children("*", "CollisionShape2D", false, false):
			shape.set_deferred("disabled", disabled)


func setup_treasure_area() -> void:
	bait.treasure_area.add_to_group("treasure_on_bait")
	var sync := sync_hitbox_treasure.bind(bait.treasure_sprite)
	bait.treasure_sprite.visibility_changed.connect(sync)
	sync.call() 


func sync_hitbox_treasure(treasure: AnimatedSprite2D) -> void:
	var disabled := not treasure.is_visible_in_tree()
	for shape in bait.treasure_area.find_children("*", "CollisionShape2D", false, false):
		shape.set_deferred("disabled", disabled)


func add_fish(fish_name: String, fish_peso: float, fish_points: float, is_shiny: bool = false) -> void:
	bait.peso += fish_peso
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
			return show_fish(blue_fish_list, has_blue_fishs, is_shiny)
		
		"red":
			has_red_fishs += 1
			return show_fish(red_fish_list, has_red_fishs, is_shiny)
		
		"golden":
			has_golden_fishs += 1
			return show_fish(golden_fish_list, has_golden_fishs, is_shiny)
		
		"treasure":
			treasure_sprite.visible = true
			return treasure_sprite
	
	return null


func show_fish(fish_list: Array[AnimatedSprite2D], amount: int, is_shiny: bool) -> AnimatedSprite2D:
	if amount > fish_list.size():
		return null
	
	var target_sprite = fish_list[amount - 1]
	target_sprite.visible = true
	target_sprite.play("shiny" if is_shiny else "default")
	return target_sprite


func sell_fish() -> void:
	if caught_fishs.is_empty(): return
	
	var fish_info: FishInfo = caught_fishs.pop_back()
	var player = bait.player
	var template: AnimatedSprite2D = fish_info.sprite
	
	if template != null: template.visible = false
	
	match fish_info.fish_name:
		"blue":
			has_blue_fishs -= 1
			if template == null: template = blue_fish_list.slice(-5).pick_random()
		"red":
			has_red_fishs -= 1
			if template == null: template = red_fish_list.slice(-5).pick_random()
		"golden":
			has_golden_fishs -= 1
			if template == null: template = golden_fish_list.slice(-5).pick_random()
	
	bait.peso = max(1, bait.peso - fish_info.peso)
	if caught_fishs.is_empty():
		bait.bait_state = "free"
	
	if template != null:
		await animate_fish(template, player, fish_info.is_shiny, fish_info.points)
		player.collect_fish_anim()


func animate_fish(template: AnimatedSprite2D, player, is_shiny: bool, points: float) -> void:
	var flying: AnimatedSprite2D = template.duplicate()
	
	for area in flying.find_children("*", "Area2D", false, false):
		flying.remove_child(area)
		area.free()
	
	template.add_sibling(flying)
	flying.global_transform = template.global_transform
	flying.visible = true
	flying.play("shiny" if is_shiny else "default")
	
	var start_pos := flying.global_position
	var follow := func(t: float):
		flying.global_position = start_pos.lerp(player.player_head.global_position, t)
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_method(follow, 0.0, 1.0, 0.35)
	
	await tween.finished
	
	player.add_points(points)
	EffectSpawner.points_label(points, Vector2(randf_range(player.coins_left.global_position.x, player.coins_right.global_position.x), player.coins_left.global_position.y), player, is_shiny)
	flying.queue_free()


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
