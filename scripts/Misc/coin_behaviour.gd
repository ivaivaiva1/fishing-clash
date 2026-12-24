extends Node2D
class_name FallingCoin

var points: int = 10
var jumping_coin: CoinJumping
@onready var sprite: AnimatedSprite2D = %Sprite
var is_alive: bool = true
@onready var destroy_anim: AnimatedSprite2D = %destroy_anim

@onready var texture_mini: Texture2D = preload("uid://jb37680fte1w")
@onready var texture_gold: Texture2D = preload("uid://cfmmwox84vcu3")
@onready var texture_blue: Texture2D = preload("uid://d0nwlh0hnv7q2")
@onready var texture_red: Texture2D = preload("uid://iqap0e5xbpys")
@onready var texture_purple: Texture2D = preload("uid://cqe3c6qaxdpxh")

var mini_color: Color = Color("fee3d2")
var gold_color: Color = Color("fffc3d")
var blue_color: Color = Color("00e6ff")
var red_color: Color = Color("ff0000")
var purple_color: Color = Color("5500ff")

var idle_anim: String
var spin_anim: String

const COIN_IN_SEA = preload("uid://v4c28pntdd6q")
var water_material: ShaderMaterial
const BLINK = preload("uid://d1yqqtu208nmx")
var blink_material: ShaderMaterial

func _ready() -> void:
	set_up_shader()
	destroy_anim.material = destroy_anim.material.duplicate()
	var coin_color: Color
	jumping_coin = get_parent() as CoinJumping
	var jumping_coin: CoinJumping = jumping_coin as CoinJumping
	
	if randf_range(0, 100) < jumping_coin.purple_chance:
		idle_anim = "idle_purple"
		spin_anim = "spin_purple"
		points = jumping_coin.purple_value
		jumping_coin.scale = Vector2(0.11, 0.11)
		jumping_coin.max_velocity = randf_range(55/1.2, 55*1.2)
		coin_color = purple_color
	elif randf_range(0, 100) < jumping_coin.red_chance:
		idle_anim = "idle_red"
		spin_anim = "spin_red"
		points = jumping_coin.red_value
		jumping_coin.scale = Vector2(1.3, 1.3)
		jumping_coin.max_velocity = randf_range(45/1.2, 45*1.2)
		coin_color = red_color
	elif randf_range(0, 100) < jumping_coin.blue_chance:
		idle_anim = "idle_blue"
		spin_anim = "spin_blue"
		points = jumping_coin.blue_value
		jumping_coin.scale = Vector2(1.35, 1.35)
		jumping_coin.max_velocity = randf_range(40/1.2, 40*1.2)
		coin_color = blue_color
	elif randf_range(0, 100) < jumping_coin.yellow_chance:
		idle_anim = "idle_gold"
		spin_anim = "spin_gold"
		points = jumping_coin.yellow_value
		jumping_coin.scale = Vector2(1.3, 1.3)
		jumping_coin.max_velocity = randf_range(35/1.2, 35*1.2)
		coin_color = gold_color
	else:
		idle_anim = "idle_mini"
		spin_anim = "spin_mini"
		points = jumping_coin.mini_value
		jumping_coin.scale = Vector2(1.1, 1.1)
		jumping_coin.max_velocity = randf_range(30/1.2, 30*1.2)
		coin_color = mini_color
	destroy_anim.material.set_shader_parameter("flash_color", coin_color)


func set_up_shader():
	water_material = ShaderMaterial.new()
	water_material.shader = COIN_IN_SEA
	water_material.set_shader_parameter("water_color", Color("4784e6"))
	water_material.set_shader_parameter("tint", 0.15)
	water_material.set_shader_parameter("opacity", 0.9)
	water_material.set_shader_parameter("wave_strength", 0.005)
	water_material.set_shader_parameter("wave_speed", 3.0)
	
	blink_material = ShaderMaterial.new()
	blink_material.shader = BLINK
	blink_material.set_shader_parameter("flash_pct", 0.0)


func is_collected(player: Player):
	sprite.material = blink_material
	var tween = create_tween()
	tween.parallel().tween_property(sprite.material, "shader_parameter/flash_pct", 1, 0.7)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)
	
	tween.finished.connect(func(): destroy_coin_anim(player))


func destroy_coin_anim(player: Player):
	jumping_coin.stop()
	player.add_points(points)
	EffectSpawner.points_label(points, global_position)
	sprite.visible = false
	jumping_coin.stop_all = true
	if jumping_coin.in_sea && !jumping_coin.spawn_picked: destroy_anim.play("on_sea")
	else: destroy_anim.play("default")
	
	await destroy_anim.animation_finished
	jumping_coin.auto_destroy()
