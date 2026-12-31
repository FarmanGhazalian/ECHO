extends StaticBody3D

func _enter_tree() -> void:
	_batch_scenery.call_deferred()

func _batch_scenery() -> void:
	# Wait for all moving assemblies and pickups to acquire their children.
	var groups := {}
	for part in get_children():
		if not part is MeshInstance3D or not part.mesh is BoxMesh or part.get_child_count():
			continue
		var mat: Material = part.mesh.material
		if mat in [steel,panel,cyan,amber] and part.visible and not part.material_override:
			if not groups.has(mat):
				groups[mat] = []
			groups[mat].append(part)
	for mat in groups:
		var parts: Array = groups[mat]
		if parts.size() < 4:
			continue
		var cube := BoxMesh.new()
		cube.material = mat
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = cube
		batch.instance_count = parts.size()
		for i in parts.size():
			var part: MeshInstance3D = parts[i]
			batch.set_instance_transform(i,part.transform.scaled_local(part.mesh.size))
			part.queue_free()
		var group := MultiMeshInstance3D.new()
		group.multimesh = batch
		add_child(group)

func box(at: Vector3, size: Vector3, material: Material, solid := true) -> MeshInstance3D:
	var model := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	model.mesh = mesh
	model.position = at
	add_child(model)
	if not solid:
		return model
	var body := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	body.shape = shape
	body.position = at
	add_child(body)
	return model

const ICE := Color("6beaff")
const GOLD := Color("ff9241")
var steel := surface(Vector2.ZERO, Vector2.ONE, 0.65)
var panel := surface(Vector2.RIGHT, Vector2.ONE, 0.55)
var cyan := strip(ICE)
var amber := strip(GOLD)

func surface(tile: Vector2, repeats: Vector2, brightness: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/textures/surface.gdshader")
	mat.set_shader_parameter("atlas",preload("res://assets/textures/sector.png"))
	mat.set_shader_parameter("tile",tile)
	mat.set_shader_parameter("repeats",repeats)
	mat.set_shader_parameter("brightness",brightness)
	return mat

func strip(tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = tint
	return mat

func light(at: Vector3, tint: Color, energy := 4.0) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = tint
	lamp.omni_range = 5.8
	lamp.light_energy = energy
	add_child(lamp)
	preload("res://scripts/mission/haze.gd").attach(lamp)

func label(at: Vector3, message: String, tint: Color, points: int) -> void:
	var sign := Label3D.new()
	sign.text = message
	sign.position = at
	sign.font_size = points
	sign.modulate = tint
	add_child(sign)

func _ready() -> void:
	var deck := surface(Vector2.ZERO,Vector2(3,8),0.85)
	var wall := surface(Vector2.RIGHT,Vector2(6,2),0.42)
	box(Vector3(0,-0.1,3),Vector3(12,0.2,30),deck)
	box(Vector3(0,6.6,3),Vector3(12,0.2,30),deck)
	for side in [-1,1]:
		box(Vector3(6*side,3.25,3),Vector3(0.2,6.5,30),wall)
		box(Vector3(0,3.25,3+15*side),Vector3(12,6.5,0.2),panel)
		box(Vector3(3.75*side,2,2),Vector3(4.5,4,0.4),panel)
		box(Vector3(side*4.55,0.58,6.6),Vector3(2,1.16,0.8),steel)
		box(Vector3(side*3.7,0.6,-5.1),Vector3(1.6,1.2,0.6),steel)
		box(Vector3(side*2,0.003,3),Vector3(0.038,0.006,29),amber,false)
		for z in range(-8,18,4):
			box(Vector3(side*5.8,3.25,z),Vector3(0.38,6.5,0.45),steel,false)
			box(Vector3(side*5.59,2.2,z),Vector3(0.06,2.7,0.09),amber if z > 3 else cyan,false)
			box(Vector3(side*4.9,5.65,z),Vector3(0.4,2.1,0.44),steel,false).rotation.z = side * 0.86
		for z in [2,-9]:
			box(Vector3(side*1.56,2,z+0.26),Vector3(0.24,4,0.5),steel,false)
			box(Vector3(side*1.56,1.7,z+0.52),Vector3(0.05,2.8,0.04),cyan,false)
	for z in range(-8,18,4):
		box(Vector3(0,6.25,z),Vector3(12,0.48,0.5),steel,false)
		box(Vector3(0,5.99,z),Vector3(2.8,0.055,0.16),cyan,false)
		light(Vector3(0,3.6,z),Color("56aeff"),3.6)
	light(Vector3(-4,2,10),GOLD)
	light(Vector3(4,1.5,-4),Color("ff5332"))
	light(Vector3(-2.6,1.5,3),ICE)
	_observation()
	_stations()

func _window(center: Vector2, size: Vector2) -> void:
	var vista := strip(Color.WHITE)
	vista.albedo_texture = preload("res://assets/textures/gallery.png")
	var glass := MeshInstance3D.new()
	var screen := QuadMesh.new()
	screen.size = size
	vista.uv1_scale = Vector3(size.x/16,size.y/6.67,1)
	vista.uv1_offset = Vector3((center.x-size.x/2+6.15)/16,(6.985-center.y-size.y/2)/6.67,0)
	screen.material = vista
	glass.mesh = screen
	glass.position = Vector3(center.x,center.y,2.21)
	add_child(glass)

func _observation() -> void:
	_window(Vector2(-3.75,3.65),Vector2(4.5,6.67))
	_window(Vector2(3.75,3.65),Vector2(4.5,6.67))
	_window(Vector2(0,5.35),Vector2(3,2.7))
	for side in [-1,1]:
		box(Vector3(3.75*side,0.46,2.28),Vector3(4.5,0.92,0.1),steel,false)
		for h in [0.93,1.19,5.9]:
			box(Vector3(3.75*side,h,2.32),Vector3(4.5,0.065,0.1),steel,false)
		box(Vector3(4.6*side,3.25,2.27),Vector3(0.1,6.5,0.1),steel,false)
	box(Vector3(0,4.14,2.32),Vector3(3.25,0.55,0.42),steel,false)
	label(Vector3(0,4.14,2.55),"02    /    NEURAL LAB",Color.WHITE,46)
	var gate := surface(Vector2.DOWN,Vector2.ONE,1.5)
	$"../Access/Bulkhead/Mesh".material_override = gate
	box(Vector3(0,5.3,2),Vector3(12,2.6,0.4),steel,false)
	$"../Access/Door/Mesh".material_override = gate
	for part in ["Left","Right","Panel"]:
		get_node("../Access/"+part+"/Mesh").material_override = panel
	box(Vector3(0,5.25,-9),Vector3(12,2.5,0.4),steel,false)
	label(Vector3(0,4.6,-8.77),"C O N T A I N M E N T     /     03",ICE,68)

func _stations() -> void:
	box(Vector3(-4,0.48,9.25),Vector3(0.9,0.96,0.65),steel,false)
	var cell := box(Vector3(-4,1.34,9.25),Vector3(0.29,0.72,0.29),steel,false)
	for height in [1.08,1.60]:
		box(Vector3(-4,height,9.25),Vector3(0.31,0.055,0.31),amber,false).reparent(cell)
	for x in [-4.07,-4,-3.93]:
		box(Vector3(x,1.34,9.4),Vector3(0.033,0.36,0.02),amber,false).reparent(cell)
	$"../Access/Cell".used.connect(cell.hide)
	box(Vector3(3.5,0.22,12),Vector3(0.65,0.44,0.52),steel,false)
	$"../Loadout/Ammo/Box".material_override = panel
	label(Vector3(-2.7,1.6,2.56),"▣   INSERT\n━━━━━━",ICE,24)
	label(Vector3(-3.55,2.95,-8.72),"CALIBRATION ORDER\n02   →   01   →   03",ICE,51)
	for x in [-4,0,4]:
		box(Vector3(x,0.025,-4),Vector3(1.85,0.05,1.8),steel,false)
		box(Vector3(x,0.055,-3.18),Vector3(1.8,0.01,0.055),cyan,false)
