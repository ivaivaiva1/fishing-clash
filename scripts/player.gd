extends CharacterBody2D
class_name Player


@onready var character_body: CharacterBody2D = self
@onready var player_movement: PlayerMovement = %PlayerMovement
@onready var collision_effect: Collision_Effect = %collision_effect
@onready var skin_handler: SkinHandler = %skin_handler
var player_name: String 
var player_color: String
var current_money: int
var current_player: int
var game_manager: GameManager
var mass: float = 10
var collision_timer: float 
var boat_size: float
var texture_boat2: Texture2D = load("res://artes joao/13-04-2026/barco_nana_motor_purpledress.png")
var texture_arrow2: Texture2D = load("res://artes joao/player_arrows/seta roxa.png")
var texture_bait2: Texture2D = load("res://artes joao/14.04.26/isca/isca 2 cinza rosa.png")
@onready var col: CollisionShape2D = %CollisionShape2D
@onready var player_head: Marker2D = %players_head
@onready var sprite: AnimatedSprite2D = %Sprite
@onready var sprite_container: Node2D = %Sprite_Container
@onready var label: Label = %Label
@onready var coins_left: Marker2D = %coins_left
@onready var coins_right: Marker2D = %coins_right


func _ready() -> void:
	boat_size = col.shape.size.x
	skin_handler.set_skins(current_player)


func add_points(value: int):
	current_money += value
	
	if player_name == "player1":
		GlobalVars.player1_money = current_money
	elif player_name == "player2":
		GlobalVars.player2_money = current_money
	elif player_name == "player3":
		GlobalVars.player3_money = current_money
	elif player_name == "player4":
		GlobalVars.player4_money = current_money
	
	GlobalVars.GameManager_intance.att_money()


func _process(delta: float) -> void:
	if global_position.y != 90.849:
		global_position.y = 90.849
	if collision_timer > 0:
		collision_timer -= delta


func send_collision_data(other_player: Player):
	var other_mass: float = other_player.mass
	var other_velocity: Vector2 = other_player.player_movement.last_velocity
	if other_player == null || other_mass == null || other_velocity == null: return
	KnockbackManager.do_collision(self, mass, player_movement.last_velocity, other_player, other_player.mass, other_player.player_movement.last_velocity)
	collision_effect.get_collision()
	other_player.collision_effect.get_collision()


func _physics_process(_delta: float) -> void:
	if collision_timer > 0: return
	
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var other = collision.get_collider()
		
		if other.is_in_group("player"):
			
			var other_clone: BoatClone = null
			
			for child in other.get_children():
				if child is BoatClone:
					other_clone = child
					break
			
			if other_clone != null:
				send_collision_data(other_clone.clone_father)
			else:
				var other_player: Player = other as Player
				send_collision_data(other_player)


func collect_fish_anim():
	do_blink(Color.WHITE)
	pump_yuumy()
	jump_yuumy()


var blink_tween: Tween
func do_blink(blink_color: Color):
	if blink_tween:
		blink_tween.kill()
	
	sprite.material.set_shader_parameter("flash_color", blink_color)
	sprite.material.set_shader_parameter("flash_pct", 0.0)
	
	blink_tween = create_tween()
	blink_tween.set_trans(Tween.TRANS_BACK)
	blink_tween.set_ease(Tween.EASE_OUT)
	
	blink_tween.tween_property(
		sprite.material,
		"shader_parameter/flash_pct",
		1,
		0.05
	)
	
	blink_tween.tween_property(
		sprite.material,
		"shader_parameter/flash_pct",
		0.0,
		0.02
	)


var pump_tween: Tween
func pump_yuumy():
	if pump_tween:
		pump_tween.kill()
	
	var original_scale := Vector2(2, 2)
	sprite.scale = original_scale
	
	pump_tween = create_tween()
	pump_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pump_tween.tween_property(
		sprite,
		"scale",
		original_scale * 1.05,
		0.08
	)
	
	pump_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	pump_tween.tween_property(
		sprite,
		"scale",
		original_scale,
		0.12
	)


var pump_steal: Tween
func pump_steal_tween():
	if pump_tween:
		pump_tween.kill()
	if pump_steal:
		pump_steal.kill()
	
	var original_scale := Vector2(2, 2)
	sprite.scale = original_scale
	
	pump_steal = create_tween()
	pump_steal.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pump_steal.tween_property(
		sprite,
		"scale:y",
		original_scale.y / 1.1,
		0.08
	)
	pump_steal.tween_property(
		sprite,
		"scale",
		original_scale,
		0.012
	)


var jump_tween: Tween
func jump_yuumy():
	if jump_tween:
		jump_tween.kill()
	sprite.rotation_degrees = 0
	jump_tween = create_tween()
	jump_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	jump_tween.parallel().tween_property(
		sprite,
		"offset:y",
		-2.5,
		0.07
	)
	jump_tween.parallel().tween_property(
		sprite,
		"rotation_degrees",
		-3.5,
		0.07
	)
	
	jump_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	jump_tween.tween_property(
		sprite,
		"offset:y",
		0,
		0.03
	)
	jump_tween.parallel().tween_property(
		sprite,
		"rotation_degrees",
		0,
		0.03
	)
