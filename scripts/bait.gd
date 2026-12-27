extends CharacterBody2D
class_name Bait


var input_action := ""
var player: Player
var player_name
@onready var bait_area: Area2D = %BaitArea
@onready var coin_spawn_area: Area2D = %coin_spawn_area
@onready var coins_area: Area2D = %CoinsArea
@onready var treasure_area: Area2D = %treasure_area
@onready var bait_sprite: Sprite2D = %BaitSprite
@export var coin_scene: PackedScene 
@export var coin_jumping_scene: PackedScene 
var bait_state: String = "free"
var treasure_scale: Vector2
@onready var coin_pos: Marker2D = %coin_pos
@onready var middle_pos: Marker2D = %middle_pos
var points = 0
@onready var bait_fishs: BaitFishs = %bait_fishs
@onready var treasure_sprite: AnimatedSprite2D = %treasure_sprite 
var sell_fish_cooldown: float = 0.15
var sell_fish_modifier_per_caught: float = 0.001
var sell_fish_timer: float = 0

signal steal_coin(player: Player, target: Node2D)


func _ready() -> void:
	player = get_parent()
	player_name = player.player_name
	input_action = player.player_name
	bait_fishs.start(self)
	treasure_sprite.material = treasure_sprite.material.duplicate()
	bait_sprite.material = bait_sprite.material.duplicate()
	
	var steal_coin_instance = get_tree().get_first_node_in_group("steal_coin")
	steal_coin.connect(steal_coin_instance.do_steal)


const SWIM_FORCE = 500.0
const MAX_SPEED = 100
const ACCELERATION = 300
var actual_boost: float
const boost_force = 20
const boost_time = 0.2
var peso: float = 1
@onready var boost_controller: BoostController = %boost_controller
var feedback_tween: Tween
func _physics_process(delta):
	player.label.text = bait_state
	check_sell_fish(delta)
	
	var target_velocity_y = 0.0
	 
	if Input.is_action_just_pressed(input_action):
		boost_controller.do_boost()
		#EffectSpawner.collect_coin_effect(global_position)
		if player.game_manager.coin_madness_enabled:
			spawn_coin_falling()
		if bait_state == "treasure":
			spawn_coin_falling()
			chest_feedback()
	
	
	if Input.is_action_pressed(input_action) || actual_boost > 0:
		#if bait_state == "treasure": return
		# Jogador segurando o botão: subir
		target_velocity_y = -(MAX_SPEED * 1.3) / peso
	else:
		# Jogador não segurando: descer
		if(bait_state == "free"):
			target_velocity_y = MAX_SPEED * 0.8
		else:
			target_velocity_y = MAX_SPEED * 0.8
	
	var adjusted_boost = actual_boost / (peso / 2)
	if(actual_boost > 0): target_velocity_y -= adjusted_boost
	
	velocity.y = move_toward(velocity.y, target_velocity_y, ACCELERATION * delta)
	
	move_and_slide()


func check_sell_fish(delta: float):
	var sell_distance: float = 30
	if bait_state == "treasure": sell_distance -= 15
	if sell_fish_timer <= 0:
		if abs(global_position.y - player.global_position.y) < sell_distance:
			if bait_fishs.caught_fishs.is_empty(): return
			var cooldown_modifier: float = bait_fishs.caught_fishs.size() * sell_fish_modifier_per_caught
			sell_fish_timer = sell_fish_cooldown - cooldown_modifier
			bait_fishs.sell_fish()
	else:
		sell_fish_timer -= delta


func get_fish(fish_name: String, fish_peso: float, fish_points: float, is_shiny: bool = false) -> void:
	if fish_name == "treasure":
		bait_state = "treasure"
	else:
		bait_state = "catch"
	bait_fishs.add_fish(fish_name, fish_peso, fish_points, is_shiny)


func reset():
	bait_state = "free"
	peso = 1
	points = 0
	bait_fishs.reset_fishs()


func spawn_coin_falling():
	var spawn_pos: Vector2
	if bait_state == "treasure":
		var shape = coin_spawn_area.get_node("CollisionShape2D").shape
		var extents = shape.extents
		var random_pos = Vector2(
			randf_range(-extents.x, extents.x),
			randf_range(-extents.y, extents.y)
		)
		spawn_pos = coin_spawn_area.to_global(random_pos)
	else:
		spawn_pos = coin_pos.global_position
	
	
	var coin = coin_jumping_scene.instantiate()
	coin.global_position = spawn_pos
	get_tree().current_scene.add_child(coin)
	var coin_jumping = coin as CoinJumping
	coin_jumping.in_sea = true


func spawn_coin_jumping():
	var coin = coin_jumping_scene.instantiate()
	coin.global_position = coin_pos.global_position
	
	get_tree().current_scene.add_child(coin)


func pulse_shader(sprite, param_name: String = "amplitude", peak_value: float = 0.03, duration: float = 0.3):
	# garante que o material não é compartilhado
	var mat = sprite.material as ShaderMaterial
	
	# mata tween anterior se quiser evitar conflito
	if sprite.has_meta("shader_tween"):
		var old_tween = sprite.get_meta("shader_tween")
		if old_tween and old_tween.is_running():
			old_tween.kill()
	
	var tween = create_tween()
	sprite.set_meta("shader_tween", tween)
	
	# sobe até o valor
	tween.tween_method(
		func(value):
			mat.set_shader_parameter(param_name, value),
		0.0,
		peak_value,
		duration * 1
	)
	
	# volta pra 0
	tween.tween_method(
		func(value):
			mat.set_shader_parameter(param_name, value),
		peak_value,
		0.0,
		duration * 0.2
	)


func chest_feedback():
	var treasure_mat = treasure_sprite.material as ShaderMaterial
	treasure_mat.set_shader_parameter("amplitude", 0.03)
	var bait_mat = bait_sprite.material as ShaderMaterial
	bait_mat.set_shader_parameter("amplitude", 0.03)
	
	if treasure_scale == null or treasure_scale.length() == 0:
		treasure_scale = treasure_sprite.scale
	
	if feedback_tween and feedback_tween.is_running():
		feedback_tween.kill()
	
	treasure_sprite.scale = treasure_scale
	
	feedback_tween = create_tween()
	
	
	var target_x
	var target_y
	if randi_range(0, 1) == 1:
		target_x = randf_range(1.1, 1.3)
		target_y = randf_range(0.7, 0.9)
	else:
		target_x = randf_range(0.7, 0.9)
		target_y = randf_range(1.1, 1.3)
	
	feedback_tween.tween_property(
		treasure_sprite,
		"scale",
		Vector2(treasure_scale.x * target_x, treasure_scale.y * target_y),
		0.1
	)
	
	feedback_tween.tween_property(
		treasure_sprite,
		"scale",
		treasure_scale,
		0.05
	).set_trans(Tween.TRANS_BOUNCE)\
	 .set_ease(Tween.EASE_OUT)
	
	feedback_tween.tween_callback(func():
		treasure_mat.set_shader_parameter("amplitude", 0.0)
		bait_mat.set_shader_parameter("amplitude", 0.0)
	)


func _on_bait_area_area_entered(area: Area2D) -> void:
	if bait_state == "treasure": return
	if area.is_in_group("fish"):
		var fish: Fish = area.get_parent() as Fish 
		if !fish.pescavel: return 
		get_fish(fish.fish_name, fish.peso, fish.points, fish.is_shiny)
		fish.is_collected(self as Bait, player.player_color)
		SfxManager.play_sfx(SoundsList.FIGHTSTICK_CLICK)
	
	if area.is_in_group("bubble"):
		var bubble: Bubble
		for child in area.get_parent().get_children():
			if child is Bubble:
				bubble = child as Bubble
				break
		bubble.destroy_bubble()
		SfxManager.play_sfx(SoundsList.get_random_bubble())


func _on_fishs_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("bubble"):
		var bubble: Bubble
		for child in area.get_parent().get_children():
			if child is Bubble:
				bubble = child as Bubble
				break
		bubble.destroy_bubble()
		SfxManager.play_sfx(SoundsList.get_random_bubble())


func _on_check_coins_timer_timeout() -> void:
	check_clouds()
	if bait_state == "treasure": return
	var overlap_areas:= coins_area.get_overlapping_areas()
	var overlap_coins: Array[Node]
	
	for area in overlap_areas:
		if area.is_in_group("coin"):
			overlap_coins.append(area)
	
	for coin in overlap_coins:
		var jumping_coin: CoinJumping = coin.get_parent() as CoinJumping
		if !jumping_coin.in_sea: return
		#if jumping_coin.current_state == CoinJumping.COIN_STATE.FOLLOW: return
		jumping_coin.start_follow(self)


func check_clouds():
	if player.game_manager.FishSpawner_intance.cloud_rain == false: return
	var overlap_areas:= bait_area.get_overlapping_areas()
	var overlap_fishs: Array[Fish]
	var overlap_sharks: Array[Shark]
	
	for area in overlap_areas:
		if area.is_in_group("fish"):
			overlap_fishs.append(area.get_parent())
		if area.is_in_group("cloud_shark"):
			overlap_sharks.append(area.get_parent())
	
	for fish in overlap_fishs:
		if fish.is_cloud:
			steal_coin.emit(player, fish)
	
	for shark in overlap_sharks:
		if shark.is_cloud:
			steal_coin.emit(player, shark)
