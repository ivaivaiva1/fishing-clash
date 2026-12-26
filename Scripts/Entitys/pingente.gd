extends CharacterBody2D
class_name Pingente

var actual_value: int
var red_value: int = 20
var purple_value: int = 50

var red_color: Color = Color("ff0000")
var purple_color: Color = Color("5500ff")

const BLINK = preload("uid://d1yqqtu208nmx")
var blink_material: ShaderMaterial

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var destroy_anim: AnimatedSprite2D = %destroy_anim
@onready var middle_pos: Marker2D = %middle_pos

var is_started: bool = false
var current_bait: Bait
var speed: float 
var gravity: float = 5
var gravity_force: float = 2

func _ready() -> void:
	blink_material = ShaderMaterial.new()
	blink_material.shader = BLINK
	blink_material.set_shader_parameter("flash_pct", 0.0)
	sprite.material = sprite.material.duplicate()
	destroy_anim.material = destroy_anim.material.duplicate()
	if randf_range(0, 100) <= 50:
		sprite.play("purple")
		actual_value = purple_value
		destroy_anim.material.set_shader_parameter("flash_color", purple_color)
	else:
		sprite.play("red")
		actual_value = red_value
		destroy_anim.material.set_shader_parameter("flash_color", red_color)


func start(bait: Bait, fish_speed: float):
	current_bait = bait
	speed = fish_speed
	is_started = true
	blink()


func _physics_process(delta: float) -> void:
	if !is_started: return
	speed -= (speed * 1.3) * delta
	gravity += gravity_force * delta
	velocity = Vector2(speed, gravity)
	move_and_slide()


func blink():
	if actual_value == red_value:
		sprite.play("red_free")
	else:
		sprite.play("purple_free")
	
	sprite.material = blink_material
	var tween = create_tween()
	
	tween.parallel().tween_property(sprite.material, "shader_parameter/flash_pct", 0.9, 1.3)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)
	
	await tween.finished
	EffectSpawner.points_label(actual_value, middle_pos.global_position)
	current_bait.player.add_points(actual_value)
	do_destroy_animation()


func do_destroy_animation():
	is_started = false
	sprite.visible = false
	destroy_anim.play("default")
	await destroy_anim.animation_finished
	queue_free()
