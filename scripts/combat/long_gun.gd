extends "res://scripts/combat/k9.gd"

func _ready() -> void:
	super._ready()
	part("Slide",Vector3(0,-0.01,-0.09),Vector3(0.091,0.125,0.38),Color("3a4753"))
	part("Stock",Vector3(0,-0.035,0.18),Vector3(0.075,0.11,0.24),Color("121923"))
	part("Grip",Vector3(0,-0.13,0),Vector3(0.064,0.16,0.08),Color("1e2226"))
	part("Barrel",Vector3(0,0,-0.46),Vector3(0.056,0.055,0.42),Color("192631"))
	part("Guard",Vector3(0,-0.03,-0.38),Vector3(0.084,0.093,0.23),Color("2e3744"))
	if spec.pellets > 1:
		part("Tube",Vector3(0,-0.061,-0.46),Vector3(0.055,0.054,0.37),Color("444952"))
		part("Pump",Vector3(0,-0.075,-0.38),Vector3(0.096,0.076,0.21),Color("bd511b"))
		return
	part("Magazine",Vector3(0,-0.15,-0.16),Vector3(0.069,0.2,0.092),Color("151b22")).rotation.x = 0.2
	part("Optic",Vector3(0,0.082,-0.06),Vector3(0.064,0.067,0.12),Color("131d22"))
	part("Sight",Vector3(0,0.085,0.002),Vector3(0.042,0.033,0.01),Color.CYAN)

func part(title: String, at: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = title
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = 0.45
	mat.roughness = 0.36
	mesh.material = mat
	node.mesh = mesh
	node.position = at
	add_child(node)
	return node
