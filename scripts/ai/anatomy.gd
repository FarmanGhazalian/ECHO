extends Node3D

@export var atlas: Texture2D = preload("res://assets/textures/specimen.png")

func shell(tile: Vector2, frontal := false, tint := Color.WHITE) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/textures/specimen.gdshader")
	mat.set_shader_parameter("atlas",atlas)
	mat.set_shader_parameter("tile",tile)
	mat.set_shader_parameter("frontal",frontal)
	mat.set_shader_parameter("tint",tint)
	return mat

func carapace(parent: Node3D, at: Vector3, dimensions: Vector3, tile: Vector2) -> void:
	var part := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1
	mesh.height = 2
	mesh.radial_segments = 24
	mesh.rings = 12
	mesh.material = shell(tile,true)
	part.mesh = mesh
	part.scale = dimensions
	part.position = at
	parent.add_child(part)

func segment(parent: Node3D, a: Vector3, b: Vector3, radius: float, mat: Material, tip := false) -> void:
	var node := MeshInstance3D.new()
	var length := a.distance_to(b)
	if tip:
		var cone := CylinderMesh.new()
		cone.radial_segments = 7
		cone.top_radius = 0
		cone.bottom_radius = radius
		cone.height = length
		node.mesh = cone
	else:
		var oval := SphereMesh.new()
		oval.radial_segments = 10
		oval.rings = 5
		oval.radius = radius
		oval.height = length + radius
		node.mesh = oval
	node.material_override = mat
	node.position = (a+b)*0.5
	node.quaternion = Quaternion(Vector3.UP,a.direction_to(b))
	parent.add_child(node)

func joint(parent: Node3D, at: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = at
	parent.add_child(pivot)
	return pivot
