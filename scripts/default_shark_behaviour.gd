extends CharacterBody2D
class_name Shark

var shark_state: SHARK_STATE = SHARK_STATE.IDLE

@onready var actual_speed: float = shark_speed
@onready var target_speed: float = shark_speed
var shark_speed: float = 30
var attack_speed: float = 150
var rest_speed: float = 10
var dir: int = 1

@onready var sprite: AnimatedSprite2D = %sprite
@onready var vision_area_right: Area2D = %vision_area_right
@onready var vision_area_left: Area2D = %vision_area_left

var is_shiny: bool = false
var shiny_chance: float = 10

@onready var clouds_container: Node2D = %clouds_container
var cloud_sprites: Array[AnimatedSprite2D]
var is_cloud: bool = false

func _ready() -> void:
	sprite.material = sprite.material.duplicate()
	if randf() < (shiny_chance / 100.0):
		is_shiny = true
		sprite.play("default_shiny")
		shark_speed = 130
		attack_speed = 240
		rest_speed = 3
		rest_duration = 15
		attack_duration = 5
		target_speed = shark_speed
	var little_clouds:= clouds_container.get_children()
	for cloud in little_clouds:
		cloud_sprites.append(cloud as AnimatedSprite2D)


func _process(delta: float) -> void:
	lerp_speed(delta)
	match shark_state:
		SHARK_STATE.IDLE:
			shark_idle(delta)
		SHARK_STATE.ATTACK:
			shark_attack(delta)
		SHARK_STATE.REST:
			resting(delta)


func _physics_process(delta: float) -> void:
	velocity.x = (dir * actual_speed * 100) * delta
	move_and_slide()


var check_timer: float
var check_cooldown: float = 0.1
func shark_idle(delta: float):
	if check_timer > 0:
		check_timer -= delta
	else:
		check_timer = check_cooldown
		find_fish()


func find_fish():
	var target_area: Area2D
	if sprite.flip_h:
		target_area = vision_area_left
	else:
		target_area = vision_area_right
	var areas_in_vision := target_area.get_overlapping_areas()
	for area in areas_in_vision:
		check_area(area)


func start_attack():
	attack_timer = attack_duration
	shark_state = SHARK_STATE.ATTACK
	if is_shiny:
		sprite.play("attack_shiny")
		return
	sprite.play("attack")


var attack_timer: float
var attack_duration: float = 10
func shark_attack(delta: float):
	target_speed = attack_speed
	if attack_timer > 0:
		attack_timer -= delta
	
	if attack_timer <= 0:
		start_rest()


func start_rest():
	rest_timer = rest_duration
	shark_state = SHARK_STATE.REST
	if is_shiny:
		sprite.play("resting_shiny")
		return
	sprite.play("resting")


var rest_timer: float
var rest_duration: float = 8
func resting(delta: float):
	target_speed = rest_speed
	if rest_timer > 0:
		rest_timer -= delta
	
	if rest_timer <= 0:
		start_idle()


func start_idle():
	target_speed = shark_speed
	shark_state = SHARK_STATE.IDLE
	if is_shiny:
		sprite.play("default_shiny")
		return
	sprite.play("default")


func _on_body_area_area_entered(area: Area2D) -> void:
	if(area.is_in_group("shark_limit_right")):
		dir = -1
		sprite.flip_h = true
		MEME_SHARK()
	if(area.is_in_group("shark_limit_left")):
		dir = 1
		sprite.flip_h = false
		MEME_SHARK()
	
	if area.is_in_group("bubble"):
		var bubble: Bubble
		for child in area.get_parent().get_children():
			if child is Bubble:
				bubble = child as Bubble
				break
		bubble.destroy_bubble()
		SfxManager.play_sfx(SoundsList.get_random_bubble())
	
	if(area.is_in_group("treasure_on_bait")):
		var bait: Bait = area.get_parent().get_parent()
		if bait != null: clean_bait(bait)
	
	if(area.is_in_group("fish_on_bait")):
		var bait: Bait = area.get_parent().get_parent().get_parent()
		if bait != null: clean_bait(bait)


func clean_bait(bait: Bait):
	if !bait.bait_fishs.caught_fishs.is_empty():
		var is_blood: int = 0
		if bait.bait_state == "treasure":
			is_blood = 2
		elif is_shiny:
			is_blood = 1
		eat_fish(is_blood)
		bait.reset()



func eat_fish(is_blood: int):
	start_attack()
	spawn_blood(is_blood)
	pump_yuumy()
	do_blink()
	ScreenShake.do_screen_shake(3, 0.1)


@onready var mouth_right_top: Marker2D = %"mouth-right-top"
@onready var mouth_right_bottom: Marker2D = %"mouth-right-bottom"
@onready var mouth_left_top: Marker2D = %"mouth-left-top"
@onready var mouth_left_bottom: Marker2D = %"mouth-left-bottom"
func spawn_blood(is_blood: int):
	var blood_pos: Vector2
	#var need_flip: bool
	if sprite.flip_h && sprite.flip_v:
		blood_pos = mouth_left_top.global_position
		#need_flip = true
	elif sprite.flip_h && !sprite.flip_v:
		blood_pos = mouth_left_bottom.global_position
		#need_flip = false
	elif !sprite.flip_h && sprite.flip_v:
		blood_pos = mouth_right_top.global_position
		#need_flip = true
	elif !sprite.flip_h && !sprite.flip_v:
		blood_pos = mouth_right_bottom.global_position
		#need_flip = false
	EffectSpawner.spawn_blood(self, is_blood, blood_pos, sprite.flip_h, sprite.flip_v)


func check_area(area: Area2D):
	if !is_cloud:
		if area.is_in_group("fish_on_bait") or area.is_in_group("treasure_on_bait"):
			start_attack()
	else:
		if area.is_in_group("bait"):
			start_attack()


var lerp_force : float = 2
func lerp_speed(delta: float) -> void:
	actual_speed = lerpf(
		actual_speed,
		target_speed,
		lerp_force * delta
	)


var was_flipedV: bool = false
var chance_flipV: float = 2
var chance_flipV_again: float = 50
var was_flipedH: bool = false
var chance_flipH: float = 2
var chance_flipH_again: float = 50
func MEME_SHARK():
	var V_chance: float
	if was_flipedH:
		V_chance = chance_flipV_again
	else:
		V_chance = chance_flipV
	var H_chance: float
	if was_flipedV:
		H_chance = chance_flipH_again
	else:
		H_chance = chance_flipH
	
	var V_rand: float = randf_range(0, 100)
	var H_rand: float = randf_range(0, 100)
	if V_rand < V_chance:
		sprite.flip_v = true
		was_flipedV = true
	else:
		sprite.flip_v = false
		was_flipedV = false
	
	if H_rand < H_chance:
		if sprite.flip_h: sprite.flip_h = false
		else: sprite.flip_h = true
		was_flipedH = true
	else:
		was_flipedH = false



var pump_tween: Tween
func pump_yuumy():
	if pump_tween:
		pump_tween.kill()
	
	var original_scale := sprite.scale
	
	pump_tween = create_tween()
	
	pump_tween.parallel().tween_property(
		sprite,
		"scale:x",
		original_scale.x * 1.3,
		0.2
	)
	
	pump_tween.parallel().tween_property(
		sprite,
		"scale:y",
		original_scale.y * 1.5,
		0.2
	)
	
	pump_tween.tween_property(
		sprite,
		"scale",
		original_scale,
		0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


var blink_tween: Tween
func do_blink():
	if blink_tween:
		blink_tween.kill()
	
	sprite.material.set_shader_parameter("flash_pct", 0.0)
	
	blink_tween = create_tween()
	blink_tween.set_trans(Tween.TRANS_BACK)
	blink_tween.set_ease(Tween.EASE_OUT)
	
	blink_tween.tween_property(
		sprite.material,
		"shader_parameter/flash_pct",
		0.55,
		0.3
	)
	
	blink_tween.tween_property(
		sprite.material,
		"shader_parameter/flash_pct",
		0.0,
		0.08
	)


func do_cloud(condition: bool):
	if condition:
		print(cloud_sprites)
		is_cloud = true
		for cloud_sprite in cloud_sprites:
			print("toca animacao porra")
			cloud_sprite.play("show")
	else:
		is_cloud = false
		for cloud_sprite in cloud_sprites:
			cloud_sprite.play("hide")


var pump_steal: Tween
func pump_steal_tween():
	if pump_steal:
		pump_steal.kill()
	print("tamo aq galera")
	
	clouds_container.scale = Vector2(1, 1)
	
	pump_steal = create_tween()
	pump_steal.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pump_steal.tween_property(
		clouds_container,
		"scale",
		Vector2(1, 1) * 1.2,
		0.08
	)
	pump_steal.tween_property(
		clouds_container,
		"scale",
		Vector2(1, 1),
		0.012
	)


enum SHARK_STATE{
	IDLE,
	ATTACK,
	REST 
}
