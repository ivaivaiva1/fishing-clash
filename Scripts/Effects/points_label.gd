extends Node2D
class_name PointsLabel

@onready var label: RichTextLabel = %Label
@onready var timer: Timer = %Timer
var shiny_color: Color = Color("ffd500")
var tick_numbers: int = 15
var middle_ticks: int = 6
var up_pos: float = 1


func start(value: int, is_shiny: bool):
	if is_shiny:
		label.add_theme_color_override("default_color", shiny_color)
		label.add_theme_font_size_override("normal_font_size", 20)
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
