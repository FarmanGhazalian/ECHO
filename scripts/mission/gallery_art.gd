extends StaticBody3D

func box(at: Vector3, size: Vector3) -> MeshInstance3D:
	var model := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	model.mesh = mesh
	model.position = at
	add_child(model)
	var body := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	body.shape = shape
	body.position = at
	add_child(body)
	return model

func _ready() -> void:
	box(Vector3(0,-0.1,3),Vector3(12,0.2,30))
	box(Vector3(0,4.1,3),Vector3(12,0.2,30))
	for side in [-1,1]:
		box(Vector3(6*side,2,3),Vector3(0.2,4,30))
		box(Vector3(0,2,3+15*side),Vector3(12,4,0.2))
		box(Vector3(3.75*side,2,2),Vector3(4.5,4,0.4))
		box(Vector3(side*4.55,0.58,6.6),Vector3(2,1.16,0.8))
		box(Vector3(side*3.7,0.6,-5.1),Vector3(1.6,1.2,0.6))
