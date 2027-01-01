extends Control

const WHITE := Color("edf7ff")
const ICE := Color("56ddff")

func _init() -> void:
	custom_minimum_size = Vector2(332,102)
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	for x in [0,84,168,228]:
		draw_rect(Rect2(x,20,10,60),WHITE)
	for y in [20,71]:
		for x in [0,84]:
			draw_rect(Rect2(x,y,68,9),WHITE)
	for x in [0,168]:
		draw_rect(Rect2(x,46,62,8),WHITE)
	var center := Vector2(295,50)
	for width in [28,18,12]:
		draw_arc(center,29,0,TAU,96,Color(0.08,0.51,1.0,0.12),width,true)
	draw_arc(center,29,0,TAU,96,ICE,8,true)
	draw_arc(center,29,0,TAU,96,Color.WHITE,2,true)
	for i in 4:
		var ray := Vector2.RIGHT.rotated(i*PI/2)
		draw_line(center+ray*21,center+ray*41,ICE,1.5,true)
		draw_arc(center,37,i*PI/2+0.13,(i+1)*PI/2-0.13,24,ICE,1,true)
