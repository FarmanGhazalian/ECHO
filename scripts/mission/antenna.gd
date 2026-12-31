extends Node3D

var head := Node3D.new()
var metal := StandardMaterial3D.new()
var trim := StandardMaterial3D.new()
var turn: Tween

func _ready() -> void:
	metal.albedo_color = Color("8294a8")
	metal.metallic = 0.52
	metal.roughness = 0.38
	trim.albedo_color = Color("1b2b40")
	_mount(self,Vector3.ZERO,Vector3.UP*2.3,0.14)
	for side in [-1,1]:
		_mount(self,Vector3(side*0.78,0,0),Vector3.UP*1.7,0.08)
	add_child(head)
	head.position.y = 2.4
	head.rotation.x = -0.52
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	metal.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.set_material(metal)
	for i in 32:
		var a := i*TAU/32
		var b := (i+1)*TAU/32
		for j in 5:
			var inner := j*0.32
			var outer := inner+0.32
			surface.add_vertex(_point(inner,a))
			surface.add_vertex(_point(outer,b))
			surface.add_vertex(_point(outer,a))
			if j > 0:
				surface.add_vertex(_point(inner,a))
				surface.add_vertex(_point(inner,b))
				surface.add_vertex(_point(outer,b))
		if i%8 == 0:
			_mount(head,_point(1.38,a),Vector3(0,0,1.21),0.025)
		_mount(head,_point(1.6,a),_point(1.6,b),0.027)
	_mount(head,Vector3(0,0,1.02),Vector3(0,0,1.42),0.14)
	surface.generate_normals()
	var bowl := MeshInstance3D.new()
	bowl.mesh = surface.commit()
	head.add_child(bowl)

func _point(r: float, angle: float) -> Vector3:
	return Vector3(r*cos(angle),r*sin(angle),0.19*r*r)

func _mount(parent: Node3D, a: Vector3, b: Vector3, width: float) -> void:
	var model := MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.radial_segments = 8
	tube.height = a.distance_to(b)
	tube.top_radius = width
	tube.bottom_radius = width
	tube.material = trim
	model.mesh = tube
	model.position = (a+b)*0.5
	model.quaternion = Quaternion(Vector3.UP,a.direction_to(b))
	parent.add_child(model)

func align_dish(degrees: int) -> void:
	if turn:
		turn.kill()
	var angle := deg_to_rad(degrees-60)
	turn = create_tween().set_trans(Tween.TRANS_SINE)
	turn.tween_property(self,"rotation:y",rotation.y+angle_difference(rotation.y,angle),0.48)
