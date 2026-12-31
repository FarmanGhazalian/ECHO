extends "res://scripts/mission/gallery_art.gd"

func _ready() -> void:
	var sky := Sky.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/textures/valley.gdshader")
	mat.set_shader_parameter("valley",preload("res://assets/textures/signal.png"))
	sky.sky_material = mat
	var environment: Environment = $"../Environment".environment
	environment.sky = sky
	environment.background_mode = Environment.BG_SKY
	var deck := surface(Vector2.ZERO,Vector2(3,8),0.84)
	box(Vector3(0,-0.1,3),Vector3(12,0.2,30),deck)
	for side in [-1,1]:
		box(Vector3(6*side,0.24,3),Vector3(0.18,0.48,30),steel)
		box(Vector3(0,0.6,3+15*side),Vector3(12,1.2,0.2),steel)
		box(Vector3(3.75*side,1.15,2),Vector3(4.5,2.3,0.4),steel)
		box(Vector3(side*4.6,1,-1.8),Vector3(1.6,2,1),panel)
	label(Vector3(-3,1.52,6.95),"BEACON   135°",ICE,36)
	_rig()
	_snow()

func _rig() -> void:
	var hatch := surface(Vector2.DOWN,Vector2.ONE,1.45)
	for part in ["Door","Bulkhead"]:
		get_node("../Access/"+part+"/Mesh").material_override = hatch
	for part in ["Left","Right","Panel"]:
		get_node("../Access/"+part+"/Mesh").material_override = panel
	$"../Loadout/Ammo/Box".material_override = panel
	for rack in $"../Loadout".racks:
		rack.get_node("Sign").position.y = 0.35
		rack.get_node("Sign").font_size = 22
	var dish := preload("res://scripts/mission/antenna.gd").new()
	dish.position = Vector3(-4.28,0,5.5)
	add_child(dish)
	$"../Access".rotated.connect(dish.align_dish)
	dish.rotation.y = -PI/3
	for s in [-1,1]:
		box(Vector3(s*2,0.37,12),Vector3(1.38,0.74,0.56),steel,false)
		box(Vector3(s*2,0.75,12.26),Vector3(1.32,0.04,0.04),cyan,false)
		box(Vector3(s*1.8,0.009,3),Vector3(0.043,0.012,29),amber,false)
		for y in [0.82,1.21]:
			box(Vector3(s*5.91,y,3),Vector3(0.09,0.08,30),steel,false)
		for z in range(-10,18,3):
			box(Vector3(s*5.91,0.67,z),Vector3(0.16,1.36,0.16),steel,false)
			box(Vector3(s*5.91,1.36,z),Vector3(0.14,0.09,0.14),amber,false)
		for z in [2,-9]:
			box(Vector3(s*1.57,2,z+0.3),Vector3(0.27,4.1,0.42),steel,false)
			box(Vector3(s*1.57,2,z+0.53),Vector3(0.07,3.6,0.04),cyan,false)
		for x in [6.7,7.6]:
			box(Vector3(s*x,2.8,-6),Vector3(0.18,10,0.18),steel,false)
			box(Vector3(s*x,7.9,-6),Vector3(0.16,0.19,0.16),amber,false)
		for i in 8:
			box(Vector3(s*7.15,i,-6),Vector3(1.38,0.1,0.09),steel,false).rotation.z = 0.84 if i%2 else -0.84
	for at in [Vector3(-3,0.52,6.98),Vector3(-3,0.52,-5),Vector3(4,0.52,9.42)]:
		box(at,Vector3(1.87,1.04,0.48),steel,false)
		box(at+Vector3(0,0.53,0.22),Vector3(1.78,0.04,0.046),cyan,false)
	box(Vector3(4,0.22,14),Vector3(0.69,0.44,0.56),steel,false)
	box(Vector3(-3,1.49,6.85),Vector3(1.92,0.6,0.09),strip(Color("071e29")),false)
	label(Vector3(0,3.3,2.21),"S U R F A C E    /    04",Color.WHITE,44)
	label(Vector3(-3,1.37,-4.79),"●   ▬   ▬   ●   ●",ICE,40)
	for z in [13,7,1,-5]:
		light(Vector3(-2.6,2.75,z),Color("67caff"),4.7)
		light(Vector3(3.2,1.82,z-1),Color("ff6829"),3.9)

func _snow() -> void:
	var snow := CPUParticles3D.new()
	snow.position = Vector3(-2,5,3)
	snow.amount = 148
	snow.lifetime = 4
	snow.preprocess = 3
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(8,2,16)
	snow.gravity = Vector3(0.84,-1.8,0.15)
	snow.direction = Vector3(1,-1,0)
	snow.initial_velocity_max = 1.2
	var flake := BoxMesh.new()
	flake.size = Vector3(0.018,0.032,0.014)
	flake.material = strip(Color("9ac7e4"))
	snow.mesh = flake
	add_child(snow)
