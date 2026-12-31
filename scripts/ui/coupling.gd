extends Control

const ICE := Color("79efff")
const GOLD := Color("ffb357")
const DIM := Color("29465c")
const Coupler = preload("res://scripts/mission/coupler.gd")
@onready var link := $"../.."

func line(y: float, words: String, points: int, tint: Color) -> void:
	draw_string(ThemeDB.fallback_font,Vector2(0,y),words,HORIZONTAL_ALIGNMENT_CENTER,1152,points,tint)

func _draw() -> void:
	draw_rect(Rect2(0,0,1152,648),Color("020a15fc"))
	draw_rect(Rect2(105,50,942,541),DIM,false,2)
	line(94,"E C H O    /    0 7      •      CENTRAL SWITCHBOARD",16,ICE)
	if link.adjusting:
		line(148,"Match each needle to its gold marker",28,Color.WHITE)
		line(194,"Each turn advances the selected needle and its neighbour to the right.",19,Color.WHITE)
		for i in 3:
			_ring(i)
	else:
		line(148,"Light all nine cells",28,Color.WHITE)
		line(194,"Each switch inverts its cell and its neighbours above, below, left and right.",19,Color.WHITE)
		for i in 9:
			var rect := Rect2(445+90*(i%3),218+90*(i/3),82,82)
			var lit: bool = (link.cells & (1 << i)) != 0
			draw_rect(rect,Color("104e64") if lit else Color("0b1a2c"))
			draw_rect(rect,ICE if lit else DIM,false,2)
			draw_circle(rect.get_center(),12,ICE if lit else DIM,lit,-1 if lit else 3,true)
			if i == link.cursor:
				draw_rect(rect.grow(3),GOLD,false,4)
	line(529,"Arrows    Select           E    Activate           F    Reset           Esc    Disconnect",18,GOLD)
	line(566,"Combat suspended during calibration",15,ICE)

func _ring(i: int) -> void:
	var center := Vector2(350+i*226,350)
	var goal := Coupler.dial(Coupler.TARGET,i)
	var value := Coupler.dial(link.rings,i)
	draw_arc(center,84,0,TAU,80,ICE if goal == value else DIM,5,true)
	if link.cursor == i:
		draw_arc(center,96,0,TAU,80,GOLD,2,true)
	for j in 4:
		var axis := Vector2.UP.rotated(j*PI/2)
		draw_circle(center+axis*84,9 if j == goal else 4,GOLD if j == goal else DIM)
		if j == value:
			draw_line(center,center+axis*68,ICE,6,true)
	draw_circle(center,10,ICE)
