extends Node

var fish_spawner: Node2D

const effect_scene: PackedScene = preload("uid://dymjc3rwm5np6")
const collision_effect_scene: PackedScene = preload("uid://bg645xjsyvikf")
const bubble_scene: PackedScene = preload("res://_scenes/effects/bubble.tscn")
const collected_coin_scene: PackedScene = preload("res://_scenes/effects/collected_coin.tscn")
const blood_scene: PackedScene = preload("res://_scenes/effects/blood.tscn")
const points_label_scene: PackedScene = preload("res://_scenes/effects/points_label.tscn")
const eletronic_pulse: PackedScene = preload("res://_scenes/effects/eletronic_pulse.tscn")

func spawn_eletronic_pulse(target_pos: Vector2, target_scale: float, target_transparency: float = 1, target_parent: Node2D = null):
	var effect = eletronic_pulse.instantiate()
	if target_parent == null: target_parent = get_tree().current_scene
	target_parent.add_child(effect)
	effect.global_position = target_pos
	effect.scale = Vector2(target_scale, target_scale)
	var default_effect = effect as DefaultEffect
	default_effect.start(target_transparency)


func spawn_blood(shark: Shark, is_blood: int, target_pos: Vector2, flip_h: bool, flip_v: bool):
	var blood_instance = blood_scene.instantiate()
	shark.add_child(blood_instance)
	blood_instance.global_position = target_pos
	if flip_v || flip_h:
		for child in blood_instance.get_children():
			if child is Sprite2D:
				child.flip_h = flip_h
				child.flip_v = flip_v
				break
	var blood_effect: BloodEffect = blood_instance as BloodEffect
	blood_effect.start(is_blood)


func spawn_effect(target_pos: Vector2, target_scale: float, target_color: String):
	var effect = effect_scene.instantiate()
	get_tree().current_scene.add_child(effect)
	# define a posição
	effect.global_position = target_pos
	effect.scale = Vector2(target_scale, target_scale)
	var effect_anim = effect as AnimatedSprite2D
	effect_anim.play(target_color)
	# adiciona na cena (usa o root atual)


func collision_effect(target_pos: Vector2):
	var effect = collision_effect_scene.instantiate()
	get_tree().current_scene.add_child(effect)
	# define a posição
	effect.global_position = target_pos



func spawn_bubble(target_pos: Vector2, target_scale: float, target_ordering: int, bubble_origin = null):
	var effect = bubble_scene.instantiate()
	
	
	fish_spawner.add_child(effect)
	effect.scale = Vector2(target_scale, target_scale)
	effect.global_position = target_pos
	effect.z_index = target_ordering
	if bubble_origin == null: return
	var bubble: Bubble
	for child in effect.get_children():
		if child is Bubble:
			bubble = child as Bubble
			break
	bubble.bubble_origin = bubble_origin



func collect_coin_effect(target_pos: Vector2):
	var effect = collected_coin_scene.instantiate()
	fish_spawner.add_child(effect)
	effect.global_position = target_pos


func points_label(label_value: int, target_pos: Vector2, target_father: Node2D = null, is_shiny: bool = false, target_size: int = 20, shiny_color: int = 0):
	var effect = points_label_scene.instantiate()
	if target_father == null: target_father = get_tree().current_scene
	target_father.add_child(effect)
	
	if target_pos.y > 476.613: target_pos.y = 476.613
	if target_pos.x < 9.796: target_pos.x = 9.796
	if target_pos.x > 531.772: target_pos.x = 531.772
	effect.global_position = target_pos
	
	var label = effect as PointsLabel
	label.start(label_value, is_shiny, target_size, shiny_color)
