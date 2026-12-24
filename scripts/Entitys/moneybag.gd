extends CharacterBody2D

var speed: float = 10
var gravity: float = 200
@export var is_in_sea: bool = false
@onready var rotation_dir: float = [-1, 1].pick_random()
@onready var rotation_speed: float = randf_range(0, 0.7)
@onready var sprite: AnimatedSprite2D = %sprite
const COIN_CONTAINER: PackedScene = preload("uid://v5n215wsuiuk")
@onready var area: Area2D = %Area2D
var luck_player: Player
@onready var destroy_anim: AnimatedSprite2D = %destroy_anim


func _ready() -> void:
	sprite.material = sprite.material.duplicate()


func _physics_process(delta: float) -> void:
	if !is_in_sea:
		if global_position.y > 84:
			is_in_sea = true
			hit_sea()
			return
		velocity.y += gravity * delta
		rotation += (rotation_speed * rotation_dir) * delta
	else:
		velocity.y = speed
	
	move_and_slide()


func hit_sea():
	look_for_luck_player()
	ScreenShake.do_screen_shake(3, 0.2)
	
	var coin_instance = COIN_CONTAINER.instantiate()
	get_tree().current_scene.add_child(coin_instance)
	coin_instance.global_position = global_position
	
	if !luck_player: 
		blink_tween()
		return
	picked_tween()
	for coin in coin_instance.get_children():
		if coin is CoinJumping:
			coin.early_collect(luck_player)


func picked_tween():
	var tween = create_tween()
	
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	
	tween.tween_property(
		sprite.material,
		"shader_parameter/flash_pct",
		1.0,
		0.2
	)
	await get_tree().create_timer(0.2).timeout
	sprite.visible = false
	destroy_anim.play("default")
	await destroy_anim.animation_finished
	queue_free()


func blink_tween():
	var tween = create_tween()
	
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	
	tween.tween_property(
		sprite.material,
		"shader_parameter/flash_pct",
		0.7,
		0.5
	)
	
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(
		sprite.material,
		"shader_parameter/flash_pct",
		0.0,
		2
	)
	
	await tween.finished
	sprite.material = null 
	await get_tree().create_timer(0.1).timeout
	
	modulate.a = 0.0
	await get_tree().create_timer(0.2).timeout
	
	modulate.a = 1.0
	await get_tree().create_timer(0.2).timeout
	
	modulate.a = 0.0
	await get_tree().create_timer(0.15).timeout
	
	modulate.a = 1.0
	await get_tree().create_timer(0.15).timeout
	
	modulate.a = 0.0
	await get_tree().create_timer(0.1).timeout
	
	modulate.a = 1.0
	await get_tree().create_timer(0.1).timeout
	
	modulate.a = 0.0
	await get_tree().create_timer(0.1).timeout
	
	modulate.a = 1.0
	await get_tree().create_timer(0.1).timeout
	
	modulate.a = 0.0
	await get_tree().create_timer(0.05).timeout
	
	modulate.a = 1.0
	await get_tree().create_timer(0.05).timeout
	
	queue_free()


func look_for_luck_player():
	var overlap_areas:= area.get_overlapping_areas()
	var overlap_baits: Array[Bait]
	for area in overlap_areas:
		if area.is_in_group("bait_coins"):
			overlap_baits.append(area.get_parent() as Bait)
	
	if overlap_baits.is_empty():
		return
	
	var closest_bait: Bait = null
	var closest_distance: float = INF
	for bait in overlap_baits:
		var distance = global_position.distance_to(bait.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest_bait = bait
	
	if closest_bait != null: luck_player = closest_bait.player
