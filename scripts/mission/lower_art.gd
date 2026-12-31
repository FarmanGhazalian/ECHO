extends "res://scripts/mission/gallery_art.gd"

func _ready() -> void:
	var deck := surface(Vector2.ZERO,Vector2(4,8),0.8)
	box(Vector3(0,-0.1,3),Vector3(16,0.2,30),deck)
	for s in [-1,1]:
		box(Vector3(s*8,0.62,3),Vector3(0.18,1.24,30),steel)
		box(Vector3(0,1.8,3+15*s),Vector3(16,3.6,0.2),steel)
		box(Vector3(s*7,2,-9),Vector3(2,4,0.4),panel)
	box(Vector3(0,0.008,9),Vector3(16,0.012,0.09),amber,false)
	$"../Access/Door/Mesh".material_override = surface(Vector2.DOWN,Vector2.ONE,1.3)
	for part in ["Left","Right","Panel"]:
		get_node("../Access/"+part+"/Mesh").material_override = panel
	var cavern := strip(Color.WHITE)
	cavern.albedo_texture = preload("res://assets/textures/lower.png")
	_vista(cavern,Vector3(0,6,-15),0)
	_vista(cavern,Vector3(0,6,21),PI)
	box(Vector3(0,10,3),Vector3(24,0.2,38),surface(Vector2.RIGHT,Vector2(4,8),0.43),false)
	var alarm := strip(Color("ff3042"))
	for side in [-1,1]:
		_vista(cavern,Vector3(12*side,6,3),-side*PI/2)
		box(Vector3(7.94*side,1.28,3),Vector3(0.09,0.045,30),alarm,false)
		for z in [-9,-3,3,9,15]:
			var x: float = 8.25*side
			box(Vector3(x,3.9,z),Vector3(0.65,8,0.9),panel,false)
			box(Vector3(x-side*0.37,2.6,z),Vector3(0.1,2.2,0.14),alarm if z < 6 else cyan,false)
			box(Vector3(x-side*1.25,6.6,z),Vector3(0.32,4,0.5),steel,false).rotation.z = side*0.83
			box(Vector3(5.8*side,0.01,z),Vector3(0.07,0.015,5.85),steel,false)
			for i in 5:
				box(Vector3(6.15*side,0.012,z+i*0.36),Vector3(0.45,0.01,0.07),amber,false).rotation.y = side*0.55
		for z in [-9,3,15]:
			light(Vector3(6.9*side,2,z),Color("ff2535") if z < 6 else ICE,5)
		box(Vector3(2*side,0.38,12),Vector3(1.55,0.76,0.72),panel,false)
		box(Vector3(2*side,0.74,12.37),Vector3(1.36,0.035,0.05),cyan,false)
		box(Vector3(3.25*side,0.025,-4.75),Vector3(0.13,0.04,5),alarm,false)
	for z in [-9,-3,3,9,15]:
		box(Vector3(0,8,z),Vector3(17,0.55,0.8),steel,false)
		box(Vector3(0,7.7,z),Vector3(6,0.07,0.32),cyan,false)
	box(Vector3(-4.5,0.49,7),Vector3(1.25,0.98,0.86),panel,false)
	box(Vector3(-4.5,0.99,7),Vector3(1.2,0.04,0.78),amber,false)
	box(Vector3(5,0.49,9.4),Vector3(1.4,0.98,0.83),panel,false)
	label(Vector3(0,3.4,-8.7),"06    /    MEMORY ARCHIVE",ICE,56)

func _vista(mat: Material, at: Vector3, yaw: float) -> void:
	var wall := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(40,17)
	quad.material = mat
	wall.mesh = quad
	wall.position = at
	wall.rotation.y = yaw
	add_child(wall)
