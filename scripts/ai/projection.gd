extends "res://scripts/ai/relay_unit.gd"

var shield: MeshInstance3D

func _ready() -> void:
	super._ready()
	light.light_color = Color("62ffea")
	if airborne:
		halo.mesh.material.albedo_color = light.light_color
		warning.mesh.material.albedo_color = light.light_color
		for side in [-1,1]:
			plate(torso,Vector3(0.13,1.1,0.35),Vector3(0.69*side,0,0),Vector2.DOWN,0.4*side)
	else:
		shield = MeshInstance3D.new()
		ring(shield,1.12,0.09)
		shield.mesh.material.albedo_color = light.light_color
		shield.rotation.x = PI/2
		shield.position = Vector3(0,1.4,0.72)
		add_child(shield)
		shield.hide()

func animate(delta: float, speed: float, charge: float, target: Vector3) -> void:
	super.animate(delta,speed,charge,target)
	if airborne:
		halo.rotation.z = hover*3
		torso.visible = charge > 0 or sin(hover*4) > -0.72
	else:
		shield.visible = get_parent().protected_now()

func destroy() -> void:
	torso.show()
	if shield:
		shield.hide()
	super.destroy()
