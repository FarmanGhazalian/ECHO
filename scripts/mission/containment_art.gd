extends "res://scripts/mission/gallery_art.gd"

func _ready() -> void:
	var deck := surface(Vector2.ZERO,Vector2(3,8),0.7)
	box(Vector3(0,-0.1,3),Vector3(12,0.2,30),deck)
	box(Vector3(0,5.1,3),Vector3(12,0.2,30),deck)
	for side in [-1,1]:
		box(Vector3(6*side,2.5,3),Vector3(0.2,5,30),deck)
		box(Vector3(0,2.5,3+15*side),Vector3(12,5,0.2),panel)
		box(Vector3(3.75*side,2.5,2),Vector3(4.5,5,0.4),steel)
	box(Vector3(0,4.5,2),Vector3(3,1,0.4),steel,false)
	box(Vector3(0,4.5,-9),Vector3(12,1,0.4),steel,false)
	label(Vector3(0,3.48,2.28),"IN  2    /    OUT  1",ICE,49)
	box(Vector3(3.64,2.12,-8.73),Vector3(2.8,1.24,0.07),strip(Color("05131f")),false)
	label(Vector3(3.64,2.12,-8.68),"01   OCCUPIED\n02   OCCUPIED\n03   VACANT",ICE,40)
	_lighting()
	_equipment()
	_tanks()

func _lighting() -> void:
	for z in range(-8,18,4):
		box(Vector3(0,4.83,z),Vector3(12,0.32,0.38),steel,false)
		box(Vector3(0,4.65,z),Vector3(2.8,0.04,0.13),cyan,false)
		for s in [-1,1]:
			box(Vector3(s*5.69,2.5,z),Vector3(0.38,5,0.42),steel,false)
			box(Vector3(s*5.47,2.48,z),Vector3(0.045,3.4,0.12),amber,false)
			box(Vector3(s*5.1,4.26,z),Vector3(0.32,1.9,0.38),steel,false).rotation.z = s*0.83
	for z in [14,8,3,-3,-8]:
		light(Vector3(-1.25,2.6,z),Color("4dbbff"),3.8)
		light(Vector3(2.4,2.1,z-0.5),Color("ff2515"),5.0)
	var gate := surface(Vector2.DOWN,Vector2.ONE,1.18)
	for part in ["Door","Bulkhead"]:
		get_node("../Access/"+part+"/Mesh").material_override = gate
	for part in ["Left","Right","Panel"]:
		get_node("../Access/"+part+"/Mesh").material_override = panel
	var red := strip(Color("ff3d1e"))
	for s in [-1,1]:
		box(Vector3(s*1.49,0.008,3),Vector3(0.034,0.01,29),red,false)
		for z in [2,-9]:
			box(Vector3(s*1.58,2,z+0.27),Vector3(0.24,4,0.42),steel,false)
			box(Vector3(s*1.58,1.81,z+0.49),Vector3(0.057,3.2,0.02),red,false)
		box(Vector3(s*4.8,0.45,8.1),Vector3(2,0.9,0.65),panel,false)
		box(Vector3(s*3,0.58,4.28),Vector3(1.32,1.16,0.52),steel,false)
		box(Vector3(s*3,1.17,4.28),Vector3(1.14,0.04,0.46),amber,false)
	label(Vector3(0,4.32,2.25),"P R E S S U R E     /     B A R",GOLD,44)
	label(Vector3(0,4.33,-8.69),"I S O L A T I O N     /     03",GOLD,48)

func _equipment() -> void:
	for s in [-1,1]:
		box(Vector3(s*2,0.36,12),Vector3(1.33,0.72,0.53),steel,false)
		box(Vector3(s*2,0.73,12),Vector3(1.24,0.02,0.36),cyan,false)
	for x in [-4,0,4]:
		box(Vector3(x,0.02,-5),Vector3(1.95,0.04,1.92),steel,false)
		box(Vector3(x,0.04,-4.12),Vector3(1.8,0.02,0.06),amber,false)
	$"../Loadout/Ammo/Box".material_override = steel
	box(Vector3(4,0.21,14),Vector3(0.58,0.42,0.48),panel,false)

func _tanks() -> void:
	var glass := strip(Color(0.82,0.89,1))
	glass.albedo_texture = preload("res://assets/textures/ward.png")
	var mesh := QuadMesh.new()
	mesh.size = Vector2(11.9,4.87)
	mesh.material = glass
	for s in [-1,1]:
		for z in [10,-3]:
			var window := MeshInstance3D.new()
			window.mesh = mesh
			window.position = Vector3(s*5.86,2.5,z)
			window.rotation.y = -s*PI/2
			add_child(window)
		var face := MeshInstance3D.new()
		face.mesh = mesh
		var slice := glass.duplicate() as StandardMaterial3D
		slice.uv1_scale = Vector3(0.37,1,1)
		slice.uv1_offset = Vector3(0 if s < 0 else 0.63,0,0)
		face.material_override = slice
		face.position = Vector3(s*3.75,2.5,2.22)
		face.scale.x = 0.37
		add_child(face)
