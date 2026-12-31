extends Control

@onready var player := $"../../Player"
const ICE := Color("56ceff")
const GOLD := Color("ffb632")
const INK := Color(0.01, 0.026, 0.05, 0.83)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var base := Vector2(28, size.y - 38)
	draw_rect(Rect2(base - Vector2(6,22), Vector2(172,36)), INK)
	draw_string(font, base, "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, ICE)
	draw_rect(Rect2(base + Vector2(23,-9), Vector2(134,7)), Color("374452"))
	draw_rect(Rect2(base + Vector2(23,-9), Vector2(1.34 * player.health,7)), ICE)
	draw_string(font, Vector2(54,38), "Main Objective", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD)
	draw_polyline(PackedVector2Array([Vector2(31,27),Vector2(42,38),Vector2(31,49),Vector2(20,38),Vector2(31,27)]), GOLD, 2, true)
	draw_circle(Vector2(31,38),3,GOLD)
	var center := Vector2(size.x - 76,76)
	draw_circle(center,51,INK)
	for radius in [24,48]:
		draw_arc(center,radius,0,TAU,64,Color("53647a"),1,true)
	var yaw: float = player.pivot.rotation.y
	draw_set_transform(center,yaw)
	draw_rect(Rect2((Vector2(-6,-12) - Vector2(player.position.x,player.position.z)) * 1.9, Vector2(12,24) * 1.9), Color("53647a"),false,1)
	draw_set_transform(center,0)
	draw_colored_polygon(PackedVector2Array([Vector2(0,-7),Vector2(5,5),Vector2(0,2),Vector2(-5,5)]), ICE)
	draw_set_transform(Vector2.ZERO,0)
