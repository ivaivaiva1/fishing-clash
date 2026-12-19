extends CharacterBody2D
class_name GoldenCloud

enum CLOUD_STATE{
	BABY_CLOUD,
	GOOD_CLOUD,
	BAD_CLOUD,
	TIRED,
	NULL
}


var current_state: CLOUD_STATE = CLOUD_STATE.BABY_CLOUD
var is_bad: bool
var target_pos_x: int
var dir
var baby_speed: float = 40.0
var bad_speed: float = 80
var bad_acceleration: float = 100.0
var bad_deceleration: float = 150.0
var player_boats: Array[Player]
@onready var sprite: AnimatedSprite2D = %sprite
@onready var area: Area2D = %Area2D
var steal_cooldown: float = 0.01
var steal_timer: float = 0.0
var time_to_leave: float = 20.0


func start(evil: bool) -> void:
	get_players()
	print(player_boats)
	
	dir = [-1, 1].pick_random()
	
	if dir > 0:
		global_position.x = -55.0
		target_pos_x = randi_range(270, 478)
	else:
		global_position.x = 600.0
		target_pos_x = randi_range(54, 270)
	
	is_bad = true if evil else false


func get_players():
	var player_nodes: Array[Node] = GlobalVars.GameManager_intance.get_children()
	
	print(player_nodes)
	
	for node in player_nodes:
		if node is Player:
			player_boats.append(node as Player)


func _physics_process(delta: float) -> void:
	state_handler(current_state, delta)
	move_and_slide()


func state_handler(state: CLOUD_STATE, delta: float):
	match state:
		CLOUD_STATE.BABY_CLOUD:
			if abs(global_position.x - target_pos_x) > 1:
				velocity.x = sign(target_pos_x - global_position.x) * baby_speed
			else:
				velocity.x = 0.0
				current_state = CLOUD_STATE.NULL
				
				await get_tree().create_timer(3).timeout
				
				if is_bad:
					steal_timer = steal_cooldown
					current_state = CLOUD_STATE.BAD_CLOUD
				else:
					current_state = CLOUD_STATE.GOOD_CLOUD
		
		
		CLOUD_STATE.GOOD_CLOUD:
			if sprite.animation != "good":
				sprite.play("good")
				dir = [-1, 1].pick_random()
			
			coin_rain()
			time_to_leave -= delta
			
			if time_to_leave <= 0:
				velocity.x = dir * baby_speed
				
				if global_position.x < -48.0 or global_position.x > 592.0:
					print("mim acabei")
					queue_free()
		
		
		CLOUD_STATE.BAD_CLOUD:
			if sprite.animation != "bad":
				sprite.play("bad")
			
			var target_player: Player = set_target()
			hunt(target_player, delta)
			
			steal_timer -= delta
			
			if steal_timer <= 0:
				steal_timer = steal_cooldown
				do_steal()
			
			time_to_leave -= delta
			if time_to_leave <= 0:
				bad_speed = abs(velocity.x)
				current_state = CLOUD_STATE.TIRED
		
		
		CLOUD_STATE.TIRED:
			if sprite.animation != "tired": sprite.play("tired")
			velocity.x = -dir * (bad_speed / 1.5)
			
			if global_position.x < -48.0 or global_position.x > 592.0:
				print("mim acabei")
				queue_free()
		
		
		CLOUD_STATE.NULL:
			pass


func set_target() -> Player:
	var near_player: Player = null
	var short_distance = INF
	
	for boat in player_boats:
		if not is_instance_valid(boat):
			continue
		
		var x_abs = abs(boat.global_position.x - global_position.x)
		
		if x_abs < short_distance:
			short_distance = x_abs
			near_player = boat
	
	return near_player


func hunt(player: Player, delta: float):
	var target_velocity: float = 0.0
	
	if player != null:
		var x_distance = player.global_position.x - global_position.x
		
		if abs(x_distance) > 5:
			target_velocity = sign(x_distance) * bad_speed
	
	var acceleration = bad_acceleration
	
	if abs(target_velocity) < abs(velocity.x):
		acceleration = bad_deceleration
	
	velocity.x = move_toward(
		velocity.x,
		target_velocity,
		acceleration * delta
	)


func do_steal():
	var overlap_bodys := area.get_overlapping_bodies()
	
	for body in overlap_bodys:
		if body is Player:
			var stealead_player = body as Player
			stealead_player.add_points(-1)


func coin_rain():
	var overlap_bodys := area.get_overlapping_bodies()
	
	for body in overlap_bodys:
		if body is Player:
			var stealead_player = body as Player
			stealead_player.add_points(1)
