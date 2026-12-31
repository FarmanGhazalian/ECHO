extends Node3D

var gunmetal := StandardMaterial3D.new()

func _ready() -> void:
	gunmetal.albedo_color = Color("435165")
	gunmetal.metallic = 0.66
	gunmetal.roughness = 0.51
	$Helmet0.scale = Vector3(0.68, 0.81, 0.84)
	$Helmet0.material_override = gunmetal
	$Rim.scale = Vector3(0.76, 0.86, 0.86)
	$Visor1.scale.x = 0.8
	$Chest2.scale = Vector3(0.7, 0.86, 0.8)
	$Pack3.scale = Vector3(0.85, 0.79, 0.68)
	$Pack3.position = Vector3(0,1.22,0.136)
	$Beacon4.hide()
	$Rim.material_override = gunmetal
	$Band7.hide()
	$Band10.hide()
	$Arm6.rotation.z = -0.18
	$Arm9.rotation.z = 0.18
	for i in [0, 2]:
		var side: int = i - 1
		var ear := get_node("Ear%d" % i)
		ear.position.x = side * 0.135
		ear.scale *= 0.73
		var shoulder := get_node("Shoulder%d" % i)
		shoulder.position.x = side * 0.29
		shoulder.rotation.z = -side * 0.45
		shoulder.mesh = rounded()
		shoulder.scale = Vector3(0.227,0.238,0.299)
		get_node("Glove%d" % i).scale = Vector3(0.69, 1.14, 0.64)
		get_node("Belt%d" % i).scale = Vector3(0.58, 0.85, 0.56)
		var strap := MeshInstance3D.new()
		strap.mesh = rounded()
		strap.position = Vector3(side * 0.145, 1.42, 0)
		strap.scale = Vector3(0.24,0.16,0.35)
		add_child(strap)
	var collar := MeshInstance3D.new()
	collar.mesh = rounded()
	collar.scale = Vector3(0.36, 0.16, 0.32)
	collar.position.y = 1.47
	add_child(collar)

func rounded() -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 16
	mesh.rings = 8
	mesh.material = gunmetal
	return mesh
