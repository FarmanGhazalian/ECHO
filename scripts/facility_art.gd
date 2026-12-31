extends Node3D

func _ready() -> void:
	var deck := surface(Vector2.ZERO, Vector2(3,6), 0.8)
	var wall := surface(Vector2.RIGHT, Vector2.ONE, 0.46, true)
	var side := surface(Vector2.RIGHT, Vector2(6,1), 0.38, true)
	var end := surface(Vector2.RIGHT, Vector2(3,1), 0.38, true)
	for part in $"../Shell".get_children():
		if part is MeshInstance3D:
			if part.name.begins_with("Deck"):
				part.material_override = deck
			elif part.name.begins_with("Roof"):
				part.material_override = deck
			elif part.name.begins_with("Side"):
				part.material_override = side
			elif part.name.begins_with("End"):
				part.material_override = end
			elif part.name.begins_with("Partition") and part.position.x > 0:
				part.material_override = surface(Vector2.RIGHT, Vector2.ONE, 1.4)
			elif part.name.begins_with("Partition"):
				part.material_override = wall
	$"../Access/Door/Mesh".material_override = surface(Vector2.DOWN, Vector2.ONE, 1.5)
	$"../Access/Left/Mesh".material_override = wall
	$"../Access/Right/Mesh".material_override = wall
	$"../Player/Suit/Pack3".material_override = surface(Vector2.ONE, Vector2.ONE, 1.8)
	for z in [6, 2, -3, -7]:
		var light := OmniLight3D.new()
		light.position = Vector3(-2.9 if z in [2,-7] else 0.6, 2.65, z)
		light.light_color = Color("ff8440") if z in [2,-7] else Color("78cfff")
		light.omni_range = 6.5
		light.light_energy = 4.6
		add_child(light)
	$"../Sign".hide()
	$"../Access/Panel/Mesh".material_override = wall
	$"../Access/Door/Mesh".scale.y = 0.8
	$"../Access/Door/Mesh".position.y = -0.4
	var target := ShaderMaterial.new()
	target.shader = preload("res://assets/textures/range.gdshader")
	$"../Loadout/Target/Plate".material_override = target
	_stand(Vector3(1.25,0.395,3), Vector3(0.59,0.79,0.42))
	_stand(Vector3(3.5,0.22,4), Vector3(0.59,0.44,0.42))
	_fit_console()
	_fit_frame()
	$"../Loadout/Ammo/Box".material_override = wall
	$"../Loadout/Target/Readout".font_size = 22
	$"../Loadout/Target/Readout".position.y = 0.63
	$"../Loadout/Pickup/Tag".font_size = 23
	$"../Loadout/Ammo/Tag".font_size = 23

func surface(tile: Vector2, repeats: Vector2, brightness := 1.0, legacy := false) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/textures/surface.gdshader")
	mat.set_shader_parameter("atlas", preload("res://assets/textures/echo.png") if legacy else preload("res://assets/textures/sector.png"))
	mat.set_shader_parameter("tile", tile)
	mat.set_shader_parameter("repeats", repeats)
	mat.set_shader_parameter("brightness", brightness)
	return mat

func _fit_console() -> void:
	var screen := Label3D.new()
	screen.text = "◈    POWER    /    09\n━━━━━━━━━━\n  ▰▰▰    ▰▰▰    ▰▰▰"
	screen.font_size = 25
	screen.modulate = Color("6deaff")
	screen.position = Vector3(-3,1.54,-8.46)
	screen.rotation.x = -0.17
	add_child(screen)
	var light := OmniLight3D.new()
	light.position = screen.position + Vector3(0,0,0.36)
	light.omni_range = 2.9
	light.light_color = Color("2bafff")
	light.light_energy = 6
	add_child(light)

func _fit_frame() -> void:
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color("263440")
	trim.metallic = 0.6
	for part in $"../Shell".get_children():
		if part.name.begins_with("Jamb") or part.name.begins_with("Stripe"):
			part.material_override = trim
	var header := trim
	$"../Shell/Header48".material_override = header
	var cap := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(3,0.8,0.3)
	box.material = trim
	cap.mesh = box
	cap.position = Vector3(0,3.6,-9)
	add_child(cap)

func _stand(at: Vector3, dimensions: Vector3) -> void:
	var stand := StaticBody3D.new()
	stand.position = at
	add_child(stand)
	var shell := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	box.material = surface(Vector2.RIGHT, Vector2.ONE, 0.56, true)
	shell.mesh = box
	stand.add_child(shell)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	stand.add_child(collision)
