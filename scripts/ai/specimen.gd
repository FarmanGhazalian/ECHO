extends "res://scripts/ai/anatomy.gd"

var spine := Node3D.new()
var skull := Node3D.new()
var limbs: Array[Node3D] = []
var legs: Array[Node3D] = []
var light := OmniLight3D.new()
var cry := AudioStreamPlayer3D.new()
var skin: ShaderMaterial
var bone: ShaderMaterial
var phase := 0.0
var flinch := 0.0
var trail: MeshInstance3D
var swipe := 0.0

func _ready() -> void:
	var alpha: bool = get_parent().designation in ["MATRON","SPITTER"]
	skin = shell(Vector2.RIGHT, false, Color("ffbcae") if alpha else Color.WHITE)
	bone = shell(Vector2.DOWN)
	add_child(spine)
	spine.position.y = 1.22
	carapace(spine,Vector3(0,0.13,0),Vector3(0.4,0.56,0.31),Vector2.ONE)
	spine.add_child(skull)
	skull.position = Vector3(0,0.58,0.34)
	carapace(skull,Vector3(0,-0.04,0.07),Vector3(0.33,0.35,0.29),Vector2.ZERO)
	for s in [-1,1]:
		segment(skull,Vector3(0.24*s,0.01,0.13),Vector3(0.16*s,-0.43,0.32),0.065,bone,true)
		for i in 4:
			segment(spine,Vector3(s*0.28,0.42-i*0.115,0.02),Vector3(s*0.05,0.28-i*0.12,0.31-i*0.055),0.044,bone)
			var reach := 1.0 if alpha else 0.65
			segment(spine,Vector3(s*0.24,0.48-i*0.08,0),Vector3(s*reach*(0.64+i*0.1),1.12-i*0.18,-0.42),0.086,skin,true)
		var arm := joint(spine,Vector3(0.37*s,0.42,0.06))
		limbs.append(arm)
		var elbow := Vector3(0.35*s,-0.55,-0.15)
		var wrist := Vector3(0.26*s,-1.02,0.42)
		segment(arm,Vector3.ZERO,elbow,0.17,skin)
		segment(arm,elbow,wrist,0.125,skin)
		for finger in [-1,0,1]:
			segment(arm,wrist+Vector3(finger*0.07,0,0),wrist+Vector3(finger*0.16,-0.4,0.23),0.055,bone,true)
		var thigh := joint(self,Vector3(s*0.19,1.1,-0.12))
		legs.append(thigh)
		var knee := Vector3(s*0.15,-0.5,0.22)
		var ankle := Vector3(s*0.1,-0.93,-0.14)
		segment(thigh,Vector3.ZERO,knee,0.18,skin)
		segment(thigh,knee,ankle,0.12,skin)
		segment(thigh,ankle,Vector3(s*0.09,-1.05,0.26),0.096,bone,true)
	if get_parent().designation == "RIPPER":
		for arm in limbs:
			segment(arm,Vector3(0,-0.86,0.39),Vector3(0,-1.5,0.94),0.13,bone,true)
	skull.add_child(light)
	light.position.z = 0.79
	light.light_color = Color("ff280d")
	light.omni_range = 2.4
	if get_parent().designation == "SPITTER":
		light.light_color = Color("80ff29")
		trail = MeshInstance3D.new()
		trail.mesh = BoxMesh.new()
		var venom := StandardMaterial3D.new()
		venom.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		venom.albedo_color = light.light_color
		trail.material_override = venom
		trail.hide()
		add_child(trail)
		for side in [-1,1]:
			segment(spine,Vector3(0.41*side,0.54,0.12),Vector3(0.52*side,0.9,-0.18),0.21,bone)
	add_child(cry)
	var audio := AudioStreamWAV.new()
	var bytes := PackedByteArray()
	for i in 10500:
		var t := i/22050.0
		var rasp := sin(650*t+sin(127*t)*4)+0.55*sin(1593*t)+randf_range(-0.34,0.34)
		bytes.append(int(60*rasp*sin(t*6.59)) & 255)
	audio.data = bytes
	audio.mix_rate = 22050
	cry.stream = audio

func animate(delta: float, speed: float, windup: float, target: Vector3) -> void:
	phase += delta*(2.5+speed*3)
	flinch = move_toward(flinch,0,delta*5)
	swipe = move_toward(swipe,0,delta*3)
	var stride := sin(phase)*minf(0.55,speed*0.23)
	for i in 2:
		legs[i].rotation.x = stride*(2*i-1)
		limbs[i].rotation.x = -legs[i].rotation.x - windup*1.3 - swipe*1.95
		limbs[i].rotation.z = (2*i-1)*(windup*0.9+0.12)
	spine.position.y = 1.21 + 0.055*sin(phase)
	spine.rotation.x = 0.18 + speed*0.055 - flinch*0.48 - windup*0.44 + swipe*0.75
	skull.rotation.z = 0.16*sin(phase*0.63)
	light.light_energy = 0.55 + windup*4 + flinch*11

	if trail:
		trail.visible = windup > 0 or swipe > 0.7
		if trail.visible:
			var start := skull.global_position
			var thickness := 0.045 if swipe > 0.7 else 0.009
			trail.global_position = start.lerp(target,0.5)
			trail.look_at(target)
			trail.mesh.size = Vector3(thickness,thickness,start.distance_to(target))

func blast() -> void:
	swipe = 1
	cry.pitch_scale = 1.25
	cry.play()

func impact() -> void:
	flinch = 1

func destroy() -> void:
	if trail:
		trail.hide()
	cry.pitch_scale = 0.61
	cry.play()
	var fall := create_tween().set_parallel()
	fall.tween_property(spine,"rotation:x",1.48,0.42)
	fall.tween_property(spine,"position:y",0.24,0.5)
	fall.tween_property(light,"light_energy",0,0.45)
	for leg in legs:
		fall.tween_property(leg,"rotation:x",-1.46,0.46)
		fall.tween_property(leg,"position:y",0.14,0.5)
