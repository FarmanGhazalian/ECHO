extends "res://scripts/mission/gallery_art.gd"

func _ready() -> void:
	var deck := surface(Vector2.ZERO,Vector2(3,8),0.84)
	box(Vector3(0,-0.1,3),Vector3(12,0.2,30),deck)
	for side in [-1,1]:
		box(Vector3(6*side,0.6,3),Vector3(0.18,1.2,30),steel)
		box(Vector3(0,0.6,3+15*side),Vector3(12,1.2,0.2),steel)
		box(Vector3(3.75*side,1.15,2),Vector3(4.5,2.3,0.4),steel)
		box(Vector3(side*4.6,1,-1.8),Vector3(1.6,2,1),panel)
	label(Vector3(-3,1.6,6.95),"BEACON   135°",ICE,36)
