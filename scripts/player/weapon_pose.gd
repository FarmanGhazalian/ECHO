extends RefCounted

# Grips are measured from the weapon's bore in local space. Both wrists follow
# one rigid transform, including during recoil and the transition to low ready.
var pose := Transform3D.IDENTITY
var support := Vector3.ZERO
var pitch := 0.0
var reload_weight := 0.0
var long_gun := false

func update(gun: Node3D, shoulder: Vector3, sight: float, aim: float, run: float, kick: float) -> void:
	var spec: Resource = gun.get("spec")
	long_gun = spec.muzzle_distance > 0.4
	var progress: float = 1.0 - float(gun.get("loading")) / spec.reload_seconds
	reload_weight = smoothstep(0.0,0.18,progress) * (1.0-smoothstep(0.74,1.0,progress))
	var ready := smoothstep(0.0,1.0,aim) * (1.0-reload_weight)
	var recoil := kick * kick * (0.075 if spec.automatic else 0.18)
	var hold := -0.42 if long_gun else -0.87
	pitch = lerpf(hold+run*0.21,sight,ready) + recoil
	pitch = lerpf(pitch,0.26,reload_weight)
	var cant := lerpf(0.54 if long_gun else 0.10,0.0,ready) + 0.38*reload_weight
	var axes := Basis(Vector3.UP,cant) * Basis(Vector3.RIGHT,pitch) * Basis(Vector3.BACK,-0.58*reload_weight)
	var rest := Vector3(0.201,-0.127,-0.29) if long_gun else Vector3(0.27,-0.38,-0.237)
	rest += shoulder + Vector3(-0.223,0.08*run,-0.035*run)
	var reach := 0.29 if long_gun else 0.52
	var stock := Vector3(0.161,1.506,-0.037) if long_gun else Vector3(0.109,1.49,-0.045)
	var target := stock + Vector3.FORWARD.rotated(Vector3.RIGHT,sight)*(reach-kick*0.055)
	target.y += kick*0.026
	var hold_point := rest.lerp(target,ready)
	hold_point = hold_point.lerp(Vector3(0.127,1.27,-0.34),reload_weight)
	pose = Transform3D(axes,hold_point)
	support = Vector3(-0.035,-0.115,-0.023)
	if long_gun:
		support = Vector3(-0.025,-0.066,-0.318)
		if gun.has_node("Pump"):
			support.z = gun.get_node("Pump").position.z + 0.035
	var fetch := smoothstep(0.06,0.33,progress) * (1.0-smoothstep(0.34,0.65,progress))
	var mag := Vector3(-0.015,-0.205,-0.16 if long_gun else 0.0)
	support = pose * support.lerp(mag,reload_weight)
	support = support.lerp(Vector3(-0.19,1.02,-0.16),fetch)

func hand(i: int) -> Vector3:
	return support if i == 0 else pose * Vector3(0,-0.108,0.008)
