extends "res://scripts/ai/choir_body.gd"

var crown: Node3D

func _ready() -> void:
	atlas = preload("res://assets/textures/sentinel.png")
	var armour := shell(Vector2.RIGHT)
	var edge := StandardMaterial3D.new()
	edge.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	edge.albedo_color = Color("83f6ff")
	chest = joint(self,Vector3.UP*2.6)
	carapace(chest,Vector3.ZERO,Vector3(1.42,1.64,1.04),Vector2.DOWN)
	skull = joint(chest,Vector3(0,1.74,0.26))
	carapace(skull,Vector3.ZERO,Vector3(0.75,0.96,0.76),Vector2.ZERO)
	segment(skull,Vector3(-0.52,0.1,0.7),Vector3(0.52,0.1,0.7),0.085,edge)
	crown = joint(chest,Vector3(0,1.26,-0.72))
	for i in 18:
		var axis := Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/18)
		segment(crown,axis*1.83,axis*2.5,0.15,armour,true)
		segment(crown,axis*1.76,axis*1.96,0.054,edge)
	for side in [-1,1]:
		var arm := joint(chest,Vector3(side,0.4,0))
		arms.append(arm)
		for i in 6:
			var base := Vector3(side*0.56,0.68-i*0.31,0)
			var tip := Vector3(side*(2.4+sin(i*0.6)*1.2),3.7-i*1.21,-1.3)
			segment(arm,base,tip,0.46,armour,true)
			segment(arm,base+Vector3.BACK*0.42,tip+Vector3.BACK*0.08,0.056,edge,true)
		carapace(arm,Vector3(side*0.52,0,0),Vector3(0.69,0.87,0.76),Vector2.DOWN)
		segment(chest,Vector3(side*0.72,-0.75,0),Vector3(side*0.4,-2.48,0),0.5,armour,true)
		segment(skull,Vector3(side*0.52,0.18,0),Vector3(side*0.89,1.51,0),0.31,armour,true)
	var core := MeshInstance3D.new()
	core.mesh = SphereMesh.new()
	core.position.z = 1.14
	core.scale = Vector3.ONE*1.55
	var plasma := ShaderMaterial.new()
	plasma.shader = preload("res://assets/textures/nucleus.gdshader")
	core.material_override = plasma
	chest.add_child(core)
	var ring := MeshInstance3D.new()
	ring.mesh = TorusMesh.new()
	ring.mesh.inner_radius = 0.77
	ring.mesh.outer_radius = 0.85
	ring.material_override = edge
	ring.rotation.x = PI/2
	ring.position.z = 1.24
	chest.add_child(ring)
	_effects()
	glow.light_color = Color("6a81ff")
	beam.material_override.albedo_color = Color("dd83ff")

func pose(delta: float, charge: float, impact: bool, furious: bool, target: Vector3) -> void:
	super.pose(delta,charge,impact,furious,target)
	crown.rotate_z(delta*(0.3+charge*2))
	for i in 2:
		arms[i].rotation.x *= 0.31
		arms[i].rotation.y = (2*i-1)*sin(elapsed)*0.25
