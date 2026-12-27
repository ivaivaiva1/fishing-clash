extends Node2D
class_name StealCoin

const FOLLOWER_COIN = preload("uid://dnbfa062vaqcq")
var coin_speed: float = 200.0 
var player_blink_color: Color = Color("ff8400")

func do_steal(player: Player, target: Node2D):
	var target_scale: float 
	var points: int
	var target_anim: String
	
	if randf() < 0.5:
		points = 50
		target_scale = 0.84
		target_anim = "spin_purple"
	else:
		points = 20
		target_scale = 1
		target_anim = "spin_red"
	
	player.pump_steal_tween()
	player.do_blink(player_blink_color)
	player.add_points(-points)
	var label_pos := Vector2(randf_range(player.coins_left.global_position.x, player.coins_right.global_position.x), player.coins_left.global_position.y)
	EffectSpawner.points_label(-points, label_pos, player, true, 16, 2)
	
	var coin := FOLLOWER_COIN.instantiate() as Node2D
	add_child(coin)
	coin.global_position = player.player_head.global_position + Vector2(0, 13)
	var coin_sprite := coin.get_child(0)
	coin_sprite.play(target_anim)
	
	var duration := coin.global_position.distance_to(target.global_position) / coin_speed
	grow_coin(coin, duration, target_scale)
	follow_fish(coin, target, duration)


func follow_fish(coin: Node2D, target: Node2D, duration: float):
	var start_pos := coin.global_position
	var target_ref: WeakRef = weakref(target)
	var follow := func(t: float):
		var get_target = target_ref.get_ref()
		if target:
			coin.global_position = start_pos.lerp(target.global_position, t)
		else:
			coin.queue_free()
	
	var tween := coin.create_tween()
	tween.tween_method(follow, 0.0, 1.0, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(coin_arrived.bind(target, coin))


func coin_arrived(target: Node2D, coin: Node2D):
	target.pump_steal_tween()
	coin.queue_free()


func grow_coin(coin: Node2D, duration: float, target_scale: float):
	coin.scale = Vector2.ZERO
	
	var tween := coin.create_tween()
	tween.tween_property(coin, "scale", Vector2(target_scale, target_scale), duration / 3)
