extends "res://scripts/mission/gallery_art.gd"

var gimbals: Array[Node3D] = []
var nucleus := Vector3(0,5.85,-6.4)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	var deck := surface(Vector2.ZERO,Vector2(4,8),0.8)
	box(Vector3(0,-0.1,3),Vector3(16,0.2,30),deck)
	for s in [-1,1]:
		box(Vector3(s*8,0.23,3),Vector3(0.18,0.46,30),steel)
		box(Vector3(0,1.8,3+15*s),Vector3(16,3.6,0.2),steel)
		box(Vector3(s*7,2,-9),Vector3(2,4,0.4),panel)
	$"../Access/Door/Mesh".material_override = surface(Vector2.DOWN,Vector2.ONE,1.35)
	for part in ["Left","Right","Panel"]:
		get_node("../Access/"+part+"/Mesh").material_override = panel
	var city := strip(Color.WHITE)
	city.albedo_texture = preload("res://assets/textures/core.png")
	for i in 4:
		var wall := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(57.6,46)
		quad.material = city
		wall.mesh = quad
		wall.rotation.y = PI*i/2
		wall.position = Vector3(0,5,3)-wall.basis.z*23
		add_child(wall)
	for s in [-1,1]:
		for z in range(-10,18,4):
			box(Vector3(s*7.95,0.84,z),Vector3(0.19,1.68,0.26),panel,false)
			box(Vector3(s*7.95,1.68,z),Vector3(0.22,0.06,0.3),amber,false)
			box(Vector3(s*5.55,0.015,z+2),Vector3(0.045,0.02,3.85),cyan,false)
		for h in [0.76,1.26]:
			box(Vector3(s*7.95,h,3),Vector3(0.09,0.09,30),steel,false)
		for z in [-7,3,14]:
			light(Vector3(s*7,1.6,z),GOLD,4.5)
			box(Vector3(s*8.6,3,z),Vector3(0.74,7,1),panel,false)
			box(Vector3(s*8.2,3.2,z),Vector3(0.1,5.8,0.12),amber,false)
		box(Vector3(2*s,0.38,12),Vector3(1.55,0.76,0.72),panel,false)
		box(Vector3(2*s,0.76,12.37),Vector3(1.45,0.035,0.06),cyan,false)
		box(Vector3(s*1.54,1.91,-8.7),Vector3(0.08,3.82,0.08),cyan,false)
		box(Vector3(s*5.75,0.75,2),Vector3(1.8,1.5,0.9),panel)
		box(Vector3(s*5.75,1.46,2.46),Vector3(1.7,0.035,0.025),amber,false)
	_stations()
	_reactor()

func _stations() -> void:
	box(Vector3(-3,0.6,5.9),Vector3(1.7,1.2,0.7),panel,false)
	box(Vector3(-3,1.22,5.9),Vector3(1.62,0.045,0.64),cyan,false)
	box(Vector3(5,0.49,9.4),Vector3(1.4,0.98,0.83),panel,false)
	label(Vector3(0,3.3,-8.74),"08    /    E C H O",ICE,58)

func _reactor() -> void:
	light(nucleus-Vector3.UP*2,ICE,7)
	var azure := strip(Color("1286ff"))
	for i in 3:
		var axis := Node3D.new()
		axis.position = nucleus
		add_child(axis)
		gimbals.append(axis)
		var radius := 1.28+0.53*i
		for edge in [false,true]:
			var rim := MeshInstance3D.new()
			var torus := TorusMesh.new()
			torus.inner_radius = radius-0.12 if not edge else radius+0.12
			torus.outer_radius = radius+0.12 if not edge else radius+0.16
			torus.material = (cyan if i != 1 else azure) if edge else panel
			torus.rings = 64
			torus.ring_segments = 8
			rim.mesh = torus
			axis.add_child(rim)
		for n in 8:
			var angle := n*PI/4
			var lug := box(nucleus+Vector3(cos(angle),0,sin(angle))*radius,Vector3(0.42,0.32,0.24),steel,false)
			lug.rotation.y = -angle
			lug.reparent(axis)
		axis.rotation.x = 0.45+i*0.56
	var sun := MeshInstance3D.new()
	sun.mesh = SphereMesh.new()
	var plasma := ShaderMaterial.new()
	plasma.shader = preload("res://assets/textures/nucleus.gdshader")
	sun.material_override = plasma
	sun.position = nucleus
	sun.scale = Vector3.ONE*1.9
	add_child(sun)
	for i in 13:
		var angle := i*TAU/13
		var at := nucleus+Vector3(0.44*cos(angle),6,0.44*sin(angle))
		box(at,Vector3(0.036,12,0.036),azure if i%2 else cyan,false)

func _process(delta: float) -> void:
	for i in gimbals.size():
		var speed := 0.26 + i*0.13
		gimbals[i].rotate_x(speed*delta)
		gimbals[i].rotate_z((i-1)*0.36*delta)
