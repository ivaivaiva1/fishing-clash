extends Node2D
class_name Eletronic

var eletronic_points: float = 200
@onready var zig_zag: ZigZag = %zig_zag
@onready var bubble: Sprite2D = %bubble
@onready var sprite: Sprite2D = %sprite
var player: Player
var bubble_popped := false
const BLINK = preload("uid://d1yqqtu208nmx")
var blink_material: ShaderMaterial
var blink_count: int = 5
var blink_duration: float = 0.7
@onready var points_pos: Marker2D = %points_pos

func start(target_y: float) -> void:
	blink_material = ShaderMaterial.new()
	blink_material.shader = BLINK
	blink_material.set_shader_parameter("flash_pct", 0.0)
	eletronic_appear(target_y)


var spawn_tween: Tween
func eletronic_appear(target_y: float):
	spawn_tween = create_tween()
	
	spawn_tween.tween_property(self, "global_position:y", target_y, 14)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_OUT)
	await spawn_tween.finished
	zig_zag.start()


func pop_bubble() -> void:
	var tween = create_tween()
	
	tween.tween_property(bubble, "scale", bubble.scale * 1.2, 0.1)\
		.set_trans(Tween.TRANS_BOUNCE)\
		.set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	bubble.hide()
	ScreenShake.do_screen_shake(3, 0.1)


func flash_sprite() -> void:
	sprite.material = blink_material
	
	var points_per_blink: float = eletronic_points / blink_count
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	for i in blink_count:
			tween.tween_property(blink_material, "shader_parameter/flash_pct", 1.0, blink_duration)
			tween.tween_callback(give_points.bind(points_per_blink))
			if i < blink_count - 1:
				tween.tween_property(blink_material, "shader_parameter/flash_pct", 0.0, blink_duration / 5.0)
	tween.tween_callback(sprite.hide)


@export var rise_distance: float = 30
@export var rise_duration: float = 5
func rise_up() -> void:
	var tween = create_tween()
	tween.tween_property(self, "global_position:y", global_position.y - rise_distance, rise_duration)\
		.set_trans(Tween.TRANS_LINEAR)\
		.set_ease(Tween.EASE_IN_OUT)


func inchar() -> void:
	#await get_tree().create_timer(1).timeout
	var tween = create_tween()
	tween.tween_property(sprite, "scale", sprite.scale * 1.1, rise_duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)


func give_points(amount: float) -> void:
	player.add_points(amount)
	EffectSpawner.points_label(amount, points_pos.global_position, self, true, 18, 1)
	EffectSpawner.spawn_eletronic_pulse(sprite.global_position, 4, 0.5, self)


func _on_area_2d_area_entered(area: Area2D) -> void:
	if bubble_popped: return
	
	if area.is_in_group("bait"):
		var bait: Bait = area.get_parent()
		if spawn_tween and spawn_tween.is_running():
			spawn_tween.kill()
			#zig_zag.start()
		if bait.bait_state != "free": return
		bubble_popped = true
		player = bait.player
		pop_bubble()
		await get_tree().create_timer(0.1).timeout
		zig_zag.queue_free()
		#inchar()
		rise_up()
		flash_sprite()
