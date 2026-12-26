extends Node2D
class_name Treasure

var treasure_peso: float = 4.5
var treasure_points: float = 500
var spawn_treasure: SpawnTreasure
@onready var zig_zag: ZigZag = %zig_zag
@onready var bubble: Sprite2D = %bubble
@onready var treasure_sprite: Sprite2D = %treasure_sprite


func _ready() -> void:
	treasure_appear()


func treasure_appear():
	var tween = create_tween()
	
	tween.tween_property(self, "global_position:y", 432, 14)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_OUT)
	await tween.finished
	zig_zag.start()


func _on_area_2d_area_entered(area: Area2D) -> void:
	if(area.is_in_group("bait")):
		var bait: Bait = area.get_parent()
		if bait.bait_state != "free": return
		spawn_treasure.treasure_caught(self as Treasure)
		bait.get_fish("treasure" ,treasure_peso, treasure_points)
		treasure_sprite.hide()
		pop_bubble()



func pop_bubble() -> void:
	var tween = create_tween()
	
	tween.tween_property(bubble, "scale", bubble.scale * 1.2, 0.1)\
		.set_trans(Tween.TRANS_BOUNCE)\
		.set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	ScreenShake.do_screen_shake(3, 0.1)
	queue_free()
