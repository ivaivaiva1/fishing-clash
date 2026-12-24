extends CharacterBody2D
class_name CoinJumping

var current_state: COIN_STATE = COIN_STATE.JUMPING
enum COIN_STATE{
	JUMPING,
	FALLING,
	FOLLOW,
	COLLECTED
}

@onready var area: Area2D = %Area2D
var in_sea: bool = false
var spawn_picked: bool = false
var alive_time: float = 0
var max_velocity: float = 40
@export_category("Movement Vars")
@export var max_pos_y: float
@export var min_speed: float
@export var max_speed: float
@export var is_up: bool
@onready var actual_speed: float = randf_range(min_speed, max_speed)
var gravity: float = 700
var sea_gravity: float = 40
var force_dir: float
@export var is_paused: bool = false
@onready var zig_zag: ZigZag = %sea_zigzag
@export var min_jump_force_y: float = 2000
@export var max_jump_force_y: float = 8000
@export var min_jump_force_x: float = 50
@export var max_jump_force_x: float = 160
@export var x_gravity: float = 200
@export var jump_direction: float 
@onready var coin_behaviour: FallingCoin = %coin_behaviour
@export var can_be_picked_early_picked: bool = true
var stop_all: bool = false
var target_bait: Bait
var follow_player: bool = false
var move_direction

@export_category("Rarity Vars")
@export var purple_chance: float
@export var red_chance: float
@export var blue_chance: float
@export var yellow_chance: float

@export_category("Value Vars")
var purple_value: float = 50
var red_value: float = 20
var blue_value: float = 10
var yellow_value: float = 5
var mini_value: float = 1


func state_handler(state: COIN_STATE, delta: float):
	match state:
		COIN_STATE.JUMPING:
			if abs(velocity.x) < 1:
				velocity.x = 0
				is_paused = true
			else:
				velocity.x = move_toward(velocity.x, 0.0, x_gravity * delta)
			
			if velocity.y > 0:
				current_state = COIN_STATE.FALLING
			
			velocity.y += gravity * delta
		
		
		COIN_STATE.FALLING:
			if abs(velocity.x) < 1:
				velocity.x = 0
				is_paused = true
			else:
				velocity.x = move_toward(velocity.x, 0.0, x_gravity * delta)
			
			var fixed_max_velocity: float = max_velocity
			if !in_sea: 
				fixed_max_velocity = 999
			if velocity.y < fixed_max_velocity:
				if in_sea:
					velocity.y += sea_gravity * delta
				else:
					velocity.y += gravity * delta
			else:
				velocity.y = max_velocity
		
		
		COIN_STATE.FOLLOW:
			if target_bait == null: return
			if !coin_behaviour.is_alive:
				global_position = target_bait.middle_pos.global_position
				return
			
			var distance = global_position.distance_to(target_bait.middle_pos.global_position)
			if distance < 5:
				collect(target_bait.player)
			
			var target_position = target_bait.middle_pos.global_position
			var direction = (target_position - global_position).normalized()
			
			var min_follow_speed = 30
			var max_follow_speed = 200
			var acceleration = 200
			
			var current_speed = max(velocity.length(), min_follow_speed)
			current_speed = move_toward(current_speed, max_follow_speed, acceleration * delta)
			
			velocity = direction * current_speed
		
		
		null:
			pass


func _ready() -> void:
	current_state = COIN_STATE.JUMPING
	do_jump()


func do_jump():
	if min_jump_force_y > 0:
		velocity.y = -randf_range(min_jump_force_y, max_jump_force_y)
	if jump_direction != 0:
		force_dir = jump_direction
	else:
		force_dir = [-1, 1].pick_random()
	velocity.x = force_dir * randf_range(min_jump_force_x, max_jump_force_x)


func start_follow(bait: Bait):
	if !coin_behaviour.is_alive: return
	if current_state == COIN_STATE.FOLLOW: return
	velocity = Vector2.ZERO
	zig_zag.queue_free()
	target_bait = bait
	current_state = COIN_STATE.FOLLOW


func _process(delta: float) -> void:
	if stop_all: return
	anim_handler()
	
	alive_time += delta
	if is_paused: return
	if is_up:
		if global_position.y < max_pos_y: auto_destroy()
	else:
		if global_position.y > 800: auto_destroy()


func _physics_process(delta: float) -> void:
	if stop_all: return
	state_handler(current_state, delta)
	move_and_slide()


func anim_handler():
	if coin_behaviour.sprite.animation != coin_behaviour.spin_anim:
		coin_behaviour.sprite.play(coin_behaviour.spin_anim)
	
	if velocity.x > 0:
		if coin_behaviour.sprite.speed_scale != 5:
			coin_behaviour.sprite.speed_scale = 5
	else:
		if coin_behaviour.sprite.speed_scale != 1:
			coin_behaviour.sprite.speed_scale = 1


func stop():
	is_paused = true
	stop_all = true


func auto_destroy():
	queue_free()


func set_bait_direction():
	if target_bait == null: return
	var difference = target_bait.middle_pos.global_position - global_position
	move_direction = difference.normalized()


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("sea"):
		if alive_time < 0.1: return
		if !coin_behaviour.is_alive: return
		in_sea = true
		velocity.y *= 0.1
		velocity.x = 0
		if zig_zag != null: zig_zag.start()
		coin_behaviour.sprite.material = coin_behaviour.water_material
	if area.is_in_group("out_screen"):
		velocity.x *= -1.15


func collect(player: Player):
	if !can_be_picked_early_picked:
		if current_state != COIN_STATE.FOLLOW:
			if velocity.x != 0:
				return
	if !coin_behaviour.is_alive: return
	coin_behaviour.is_alive = false
	coin_behaviour.is_collected(player)
	velocity *= 0.05


func early_collect(player: Player):
	spawn_picked = true
	coin_behaviour.is_alive = false
	coin_behaviour.is_collected(player)
