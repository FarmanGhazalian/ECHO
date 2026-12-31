extends "res://scripts/ai/chassis.gd"

var halo: MeshInstance3D
var warning: MeshInstance3D

func _ready() -> void:
	super._ready()
	if airborne:
		halo = MeshInstance3D.new()
		warning = MeshInstance3D.new()
		light.light_color = Color("bc56ff")
		ring(halo,1.12,0.055)
		torso.add_child(halo)
		ring(warning,get_parent().attack_range,0.05)
		warning.position.y = 0.04
		warning.hide()
		add_child(warning)
	else:
		light.light_color = Color("ff4626")
		for side in [-1,1]:
			plate(torso,Vector3(0.2,0.26,1.18),Vector3(side*0.58,0.46,0.23),Vector2.DOWN)
			plate(torso,Vector3(0.13,0.14,0.68),Vector3(side*0.58,0.46,0.96),Vector2.ONE)
			plate(torso,Vector3(0.09,0.68,0.1),Vector3(side*0.4,0.66,-0.25),Vector2.RIGHT,side*-0.21)

func ring(node: MeshInstance3D, radius: float, thickness: float) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius-thickness
	mesh.outer_radius = radius+thickness
	mesh.rings = 48
	mesh.ring_segments = 6
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("e371ff")
	mesh.material = mat
	node.mesh = mesh

func animate(delta: float, speed: float, charge: float, target: Vector3) -> void:
	super.animate(delta,speed,charge,target)
	if airborne:
		beam.hide()
		halo.rotation.x = 0.28+sin(hover)*0.2
		warning.visible = charge > 0 or pulse > 0
		warning.position.y = 0.05 + pulse*5

func destroy() -> void:
	if airborne:
		warning.hide()
	super.destroy()
