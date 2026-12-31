extends "res://scripts/mission/gallery_art.gd"

const Recall = preload("res://scripts/mission/recall.gd")

func _ready() -> void:
	var deck := surface(Vector2.ZERO,Vector2(4,8),0.8)
	box(Vector3(0,-0.1,3),Vector3(16,0.2,30),deck)
	for s in [-1,1]:
		box(Vector3(s*8,0.62,3),Vector3(0.18,1.24,30),steel)
		box(Vector3(0,1.8,3+15*s),Vector3(16,3.6,0.2),steel)
		box(Vector3(s*7,2,-9),Vector3(2,4,0.4),panel)
	var tiles := surface(Vector2.RIGHT,Vector2(6,2),0.46)
	box(Vector3(0,8,3),Vector3(17,0.2,30),tiles,false)
	box(Vector3(0,5,-10),Vector3(16,7,0.3),tiles,false)
	box(Vector3(0,5,17.9),Vector3(16,7,0.3),tiles,false)
	$"../Access/Door/Mesh".material_override = surface(Vector2.DOWN,Vector2.ONE,1.6)
	for part in ["Left","Right","Panel"]:
		get_node("../Access/"+part+"/Mesh").material_override = panel
	for side in [-1,1]:
		box(Vector3(side*8.1,4,3),Vector3(0.22,8,30),tiles,false)
		box(Vector3(2*side,0.38,12),Vector3(1.55,0.76,0.72),panel,false)
		box(Vector3(2*side,0.76,12.37),Vector3(1.45,0.035,0.06),cyan,false)
		for z in range(-8,18,4):
			var x: float = side*7.8
			box(Vector3(x,4,z),Vector3(0.48,8,0.6),panel,false)
			box(Vector3(x-side*0.31,3.7,z),Vector3(0.1,6.7,0.09),amber if z%8 == 0 else cyan,false)
			box(Vector3(side*6.8,6.9,z),Vector3(0.6,3.1,0.55),steel,false).rotation.z = side*0.83
			box(Vector3(side*6,0.015,z),Vector3(0.05,0.015,3.7),amber,false)
			box(Vector3(side*2.7,7.83,z),Vector3(4.8,0.06,0.15),cyan,false)
		for z in [-6,2,10]:
			light(Vector3(side*6.4,2,z),GOLD if z == 2 else ICE,5)
			_screen(Vector3(side*7.48,3.25,z),-side*PI/2,Vector2(3.3,1.45),2 if z == 2 else 1)
	for i in 3:
		var x := 4*i-4
		box(Vector3(x,0.42,4.91),Vector3(2.24,0.84,0.6),panel,false)
		box(Vector3(x,0.85,4.91),Vector3(2.34,0.055,0.63),cyan,false)
		_screen(Vector3(x,1.64,4.95),0,Vector2(2.6,1.13),i)
		light(Vector3(x,1.4,5.4),GOLD if i == 0 else ICE,1.7)
	box(Vector3(5,0.49,9.4),Vector3(1.4,0.98,0.83),panel,false)
	_screen(Vector3(0,5.67,-9.44),0,Vector2(8.8,3.8),2)
	label(Vector3(0,3.44,-8.7),"07   /   THE CORE",ICE,56)
	for side in [-1,1]:
		box(Vector3(side*1.55,1.9,-8.7),Vector3(0.075,3.8,0.05),amber,false)
	light(Vector3(0,3,-7),ICE,3)

func _screen(at: Vector3, yaw: float, dimensions: Vector2, index: int) -> void:
	var projection := Sprite3D.new()
	projection.texture = Recall.still(index)
	projection.position = at
	projection.rotation.y = yaw
	projection.pixel_size = dimensions.x / projection.texture.get_width()
	projection.modulate = Color(0.73,0.92,1)
	add_child(projection)
	var border := box(at-projection.basis.z*0.06,Vector3(dimensions.x+0.09,dimensions.y+0.1,0.085),steel,false)
	border.rotation.y = yaw
