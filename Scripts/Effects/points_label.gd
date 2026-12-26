extends Node2D
class_name PointsLabel

@onready var label: RichTextLabel = %Label
@onready var timer: Timer = %Timer
var shiny_color0: Color = Color("ffd500")
var shiny_color1: Color = Color("aeb4b8ff")
var shiny_color2: Color = Color("ff9494")
var tick_numbers: int = 15
var middle_ticks: int = 6
var up_pos: float = 1
var target_size: int


func start(value: int, is_shiny: bool, target_size: int = 20, shiny_color: int = 0):
	if is_shiny:
		var target_color: Color
		if shiny_color == 0:
			target_color = shiny_color0
		elif shiny_color == 1:
			target_color = shiny_color1
		elif shiny_color == 2:
			target_color = shiny_color2
		label.add_theme_color_override("default_color", target_color)
		label.add_theme_font_size_override("normal_font_size", target_size)
		label.z_index += 1
		timer.wait_time *= 0.7
		tick_numbers = 22
		middle_ticks = 9
	label.text = str(value)
	
	
	var death_tick: int = tick_numbers - 1
	for i in tick_numbers:
		global_position.y -= up_pos
		if i > middle_ticks:
			if visible:
				visible = false
			else:
				visible = true
		timer.start()
		await timer.timeout
		if i == death_tick:
			queue_free()
