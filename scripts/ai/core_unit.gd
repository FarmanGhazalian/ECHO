extends "res://scripts/ai/relay_unit.gd"

func _ready() -> void:
	super._ready()
	light.light_color = Color("ff891e")
	if airborne:
		halo.mesh.material.albedo_color = light.light_color
		warning.mesh.material.albedo_color = light.light_color
		for i in 8:
			var angle := TAU*i/8.0
			plate(torso,Vector3(0.34,0.47,0.28),Vector3(cos(angle)*0.8,sin(angle)*0.8,0.15),Vector2.DOWN,angle)
	else:
		beam.material_override.albedo_color = Color("ff4488")
		for s in [-1,1]:
			plate(torso,Vector3(0.44,0.76,0.63),Vector3(0.82*s,0.25,0),Vector2.DOWN,0.22*s)

func animate(delta: float, speed: float, charge: float, target: Vector3) -> void:
	var repeating: bool = not airborne and get_parent().repeat_delay > 0
	super.animate(delta,speed,0.95 if repeating else charge,target)
	if airborne:
		halo.rotation.x = 1.35 - charge
		halo.rotation.z = hover
