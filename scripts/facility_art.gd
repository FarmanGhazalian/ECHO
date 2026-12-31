extends Node3D

func _ready() -> void:
	var deck := surface(Vector2.ZERO, Vector2(5,10), 0.48)
	var wall := surface(Vector2.RIGHT, Vector2.ONE)
	var side := surface(Vector2.RIGHT, Vector2(6,1))
	var end := surface(Vector2.RIGHT, Vector2(3,1))
	for part in $"../Shell".get_children():
		if part is MeshInstance3D:
			if part.name.begins_with("Deck") or part.name.begins_with("Roof"):
				part.material_override = deck
			elif part.name.begins_with("Side"):
				part.material_override = side
			elif part.name.begins_with("End"):
				part.material_override = end
			elif part.name.begins_with("Partition"):
				part.material_override = wall
	$"../Access/Door/Mesh".material_override = surface(Vector2.DOWN, Vector2.ONE, 1.5)
	$"../Access/Left/Mesh".material_override = wall
	$"../Access/Right/Mesh".material_override = wall
	$"../Player/Suit/Pack3".material_override = surface(Vector2.ONE, Vector2.ONE, 1.8)
	for z in [6, 0, -7]:
		var light := OmniLight3D.new()
		light.position = Vector3(1.8 if z == 6 else -1.8, 2.9, z)
		light.light_color = Color("ff8440") if z == -7 else Color("78cfff")
		light.omni_range = 6.5
		light.light_energy = 3.5
		add_child(light)

func surface(tile: Vector2, repeats: Vector2, brightness := 1.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/textures/surface.gdshader")
	mat.set_shader_parameter("atlas", preload("res://assets/textures/echo.png"))
	mat.set_shader_parameter("tile", tile)
	mat.set_shader_parameter("repeats", repeats)
	mat.set_shader_parameter("brightness", brightness)
	return mat
