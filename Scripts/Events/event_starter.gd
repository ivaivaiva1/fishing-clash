extends Node2D

const GOLDEN_CLOUD = preload("uid://cn1bth23ec8ki")

enum EVENTS_LIST{
	RED_RAIN,
	SHINY_RAIN,
	BIG_TREASURE,
	CEGONHAS,
	CHEST_FISH,
	PINGENTE,
	GOOD_CLOUD,
	BAD_CLOUD,
	ELETRONICS,
	CLOUD_RAIN
}

@onready var fish_spawner: FishSpawner = %Fish_Spawner
@onready var spawn_treasure: SpawnTreasure = %SpawnTreasure
@onready var spawn_eletronics: SpawnEletronics = %SpawnEletronics
@onready var cegonha_spawner: CegonhasSpawner = %CegonhaSpawner
var banished_events: Array[int] = []
@onready var spawn_event_counter: float = randf_range(20, 40)
var last_event_is_checked: bool = false
var events_spawned: int = 0
@onready var game_fps: Label = %game_fps


func _ready() -> void:
	randomize()


func _process(delta: float) -> void:
	if last_event_is_checked: return
	if spawn_event_counter > 0:
		spawn_event_counter -= delta
	else: 
		spawn_event_counter = 999
		spawn_event()
	
	if GlobalVars.GameManager_intance.time_left < 20:
		last_event_is_checked = true
		if spawn_event_counter < 10:
			spawn_event()
	
	game_fps.text = str(int(spawn_event_counter))
	if Input.is_action_just_pressed("treasure"):
		spawn_event()


func spawn_event():
	var sort_number:= true
	var event_index: int 
	while(sort_number):
		event_index = EVENTS_LIST.values().pick_random()
		if !banished_events.has(event_index):
			sort_number = false
	
	var big_cooldown: bool = true
	if events_spawned == 0: event_index = 9
	events_spawned += 1
	
	match event_index:
		0:
			banished_events.append(event_index)
			fish_spawner.do_red_rain()
		1:
			ScreenShake.do_screen_shake(3, 0.15)
			blink_scenary()
			await get_tree().create_timer(0.2).timeout
			fish_spawner.do_shiny_rain()
			big_cooldown = false
		2:
			spawn_treasure.spawn_treasure()
			big_cooldown = false
		3:
			cegonha_spawner.do_cegonhas()
			big_cooldown = false
		4:
			fish_spawner.spawn_chest_fish()
			big_cooldown = false
		5:
			banished_events.append(event_index)
			fish_spawner.do_pingente()
		6:
			banished_events.append(event_index)
			spawn_good_cloud()
		7:
			banished_events.append(event_index)
			spawn_bad_cloud()
		8:
			spawn_eletronics.start()
		9:
			banished_events.append(event_index)
			fish_spawner.do_cloud_rain()
		null:
			push_error("evento invalido")
	set_event_counter(big_cooldown)


func set_event_counter(big_cooldown: bool):
	var min_cooldown: float
	var max_cooldown: float
	if big_cooldown:
		min_cooldown = 40
		max_cooldown = 60
	else:
		min_cooldown = 20
		max_cooldown = 35
	spawn_event_counter = randf_range(min_cooldown, max_cooldown)


func spawn_good_cloud():
	var good_cloud_instance := GOLDEN_CLOUD.instantiate()
	add_child(good_cloud_instance)
	var good_cloud: GoldenCloud = good_cloud_instance as GoldenCloud
	good_cloud.start(false)


func spawn_bad_cloud():
	var bad_cloud_instance := GOLDEN_CLOUD.instantiate()
	add_child(bad_cloud_instance)
	var bad_cloud: GoldenCloud = bad_cloud_instance as GoldenCloud
	bad_cloud.start(true)


@onready var blink: ColorRect = %blink

func blink_scenary():
	blink.color = Color(0, 0, 0, 0)
	
	var tween = create_tween()
	tween.tween_property(blink, "color:a", 1.0, 0.08)
	tween.tween_property(blink, "color:a", 0.0, 0.5)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)
