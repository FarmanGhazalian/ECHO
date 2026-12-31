extends "res://scripts/mission/signal_art.gd"

func _ready() -> void:
	var sky := Sky.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/textures/valley.gdshader")
	mat.set_shader_parameter("valley",preload("res://assets/textures/survival.png"))
	mat.set_shader_parameter("framing",Vector2(0.61,1.08))
	mat.set_shader_parameter("upper_fade",Vector2(0.51,0.57))
	sky.sky_material = mat
	var environment: Environment = $"../Environment".environment
	environment.sky = sky
	environment.background_mode = Environment.BG_SKY
	var deck := surface(Vector2.ZERO,Vector2(4,8),0.9)
	box(Vector3(0,-0.1,3),Vector3(16,0.2,30),deck)
	for side in [-1,1]:
		box(Vector3(8*side,0.48,3),Vector3(0.2,0.96,30),steel)
		box(Vector3(0,0.48,3+side*15),Vector3(16,0.96,0.2),steel)
	box(Vector3(-4.5,0.024,7),Vector3(2.4,0.048,2),panel,false)
	$"../Supply/Sign".font_size = 34
	$"../Supply/Sign".billboard = BaseMaterial3D.BILLBOARD_ENABLED
	$"../Supply/Sign".position.y = 0.56
	_detail()
	_snow()

func _detail() -> void:
	var red := strip(Color("ff4523"))
	var mint := strip(Color("54ffd5"))
	for side in [-1,1]:
		box(Vector3(-4.5+side*1.14,0.054,7),Vector3(0.08,0.01,2),mint,false)
		box(Vector3(-4.5,0.054,7+side*0.96),Vector3(2.4,0.01,0.08),mint,false)
	for i in 3:
		box(Vector3(-4.8+0.3*i,0.054,7),Vector3(0.16,0.01,0.64),mint,false)
	for side in [-1,1]:
		var x: float = side*7.94
		for z in range(-11,18,4):
			box(Vector3(x,1.05,z),Vector3(0.18,2.1,0.22),panel,false)
			box(Vector3(x,2.1,z),Vector3(0.22,0.09,0.28),red,false)
			box(Vector3(5.65*side,0.014,z+1),Vector3(0.044,0.02,3.88),amber,false)
			box(Vector3(2.85*side,0.014,z+1),Vector3(0.055,0.02,3.88),steel,false)
		for h in [1.14,1.46]:
			box(Vector3(x,h,3),Vector3(0.09,0.09,30),steel,false)
		for z in [-9,3,15]:
			box(Vector3(x+side*0.6,2.5,z),Vector3(0.94,6.5,1.14),panel,false)
			box(Vector3(x,3.2,z),Vector3(0.1,3.95,0.14),amber,false)
			box(Vector3(x+side*0.6,5.8,z),Vector3(1,0.08,1.2),cyan,false)
			light(Vector3(6.3*side,1.8,z),GOLD if z == 3 else ICE,4)
		for z in [-11.88,17.88]:
			box(Vector3(side*5.2,1.95,z),Vector3(1.38,4.8,0.72),steel,false)
			box(Vector3(side*5.2,4.42,z),Vector3(1.45,0.12,0.78),red,false)
			box(Vector3(side*5.2,2.5,z+0.38),Vector3(0.28,2.85,0.06),cyan,false)
	for point in $"../Access".get_children():
		var pad := MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius = 1.05
		ring.outer_radius = 1.1
		ring.rings = 36
		ring.ring_segments = 6
		ring.material = red
		pad.mesh = ring
		pad.position = point.position + Vector3.UP*0.025
		add_child(pad)
	for i in 24:
		var angle := TAU*i/24
		var tick := box(Vector3(sin(angle)*3.8,0.013,3+cos(angle)*3.8),Vector3(0.45,0.02,0.055),cyan,false)
		tick.rotation.y = angle
	label(Vector3(0,1.72,-11.78),"S U R V I V A L     /     09",ICE,56)
