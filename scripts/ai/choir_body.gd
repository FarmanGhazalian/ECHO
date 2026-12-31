extends "res://scripts/ai/anatomy.gd"

var arms: Array[Node3D] = []
var chest: Node3D
var skull: Node3D
var glow := OmniLight3D.new()
var roar := AudioStreamPlayer3D.new()
var beam := MeshInstance3D.new()
var elapsed := 0.0
var recoil := 0.0

func _ready() -> void:
	atlas = preload("res://assets/textures/choir.png")
	var skin := shell(Vector2.RIGHT)
	chest = joint(self,Vector3(0,2.6,0))
	skull = joint(chest,Vector3(0,1.77,0.58))
	carapace(chest,Vector3.ZERO,Vector3(1.95,1.85,1.07),Vector2.ONE)
	carapace(chest,Vector3(0,0,1.14),Vector3(0.79,0.79,0.56),Vector2.DOWN)
	carapace(skull,Vector3.ZERO,Vector3(1.16,1.26,1),Vector2.ZERO)
	for s in [-1,1]:
		for i in 5:
			segment(chest,Vector3(s*1.2,0.84,0),Vector3(s*(1.15+i*0.53),3.82-i*0.51,-0.86),0.32,skin,true)
		for i in 2:
			var hip := Vector3(1.1*s,1.87,-i*0.95)
			var knee := Vector3((2.4+i*1.1)*s,2.1,1.0-i*2)
			segment(self,hip,knee,0.54,skin)
			segment(self,knee,Vector3((2.1+i*1.34)*s,0,1.74-i*2.66),0.47,skin,true)
		var arm := joint(chest,Vector3(s*1.5,0.72,0))
		arms.append(arm)
		var elbow := Vector3(1.91*s,-0.39,0.12)
		var wrist := Vector3(1.59*s,-1.89,1.43)
		segment(arm,Vector3.ZERO,elbow,0.64,skin)
		segment(arm,elbow,wrist,0.48,skin)
		carapace(arm,elbow,Vector3(0.61,0.63,0.58),Vector2.DOWN)
		for digit in [-1,0,1]:
			var knuckle := wrist+Vector3(digit*0.24,0,0)
			segment(arm,knuckle,knuckle+Vector3(digit*0.28,-1.16,0.68),0.19,skin,true)
		segment(skull,Vector3(0.68*s,0.44,0),Vector3(s*1.48,1.64,-0.57),0.32,skin,true)
	_effects()

func _effects() -> void:
	add_child(glow)
	glow.position = Vector3(0,2.58,2.04)
	glow.light_color = Color("ff210e")
	glow.omni_range = 5.2
	add_child(beam)
	beam.mesh = BoxMesh.new()
	var flare := StandardMaterial3D.new()
	flare.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flare.albedo_color = Color("ffca91")
	beam.material_override = flare
	beam.hide()
	_sound()

func _sound() -> void:
	add_child(roar)
	var clip := AudioStreamWAV.new()
	var samples := PackedByteArray()
	for i in 22050:
		var t := i/22050.0
		var growl := sin(715*t/(1+1.2*t)+sin(t*96)*3.8)+0.7*sin(319*t)+randf_range(-0.34,0.34)
		samples.append(int(57*growl*minf(1,t*30)*(1-t)) & 255)
	clip.data = samples
	roar.stream = clip
	roar.unit_size = 10

func pose(delta: float, charge: float, impact: bool, furious: bool, target: Vector3) -> void:
	elapsed += delta*(1.55 if furious else 1.0)
	recoil = move_toward(recoil,0,delta*4.0)
	chest.position.y = 2.6+sin(elapsed*2)*0.062
	skull.rotation.y = clampf(atan2(target.x,target.z-global_position.z),-0.74,0.74)
	skull.rotation.x = 0.13+sin(elapsed)*0.075-charge*0.29-recoil*0.18
	for i in 2:
		arms[i].rotation.x = -charge*1.34+sin(elapsed*2+i*PI)*0.12
		arms[i].rotation.z = (2*i-1)*(0.08+charge*0.41)
	glow.light_energy = 1.6+charge*5+recoil*7+(9 if impact else 0)
	beam.visible = impact

func hit() -> void:
	recoil = 1

func strike(target: Vector3, circle: bool) -> void:
	roar.pitch_scale = 0.81 if circle else 1.3
	roar.play()
	var end := to_local(target)
	var start := Vector3(0,2.6,1.55)
	beam.position = (start+end)*0.5
	beam.basis = Basis.looking_at(end-start,Vector3.RIGHT).scaled_local(Vector3(0.24,0.24,start.distance_to(end)))

func collapse() -> void:
	beam.hide()
	roar.pitch_scale = 0.57
	roar.play()
	var tween := create_tween().set_parallel()
	tween.tween_property(glow,"light_energy",0,0.55)
	tween.tween_property(skull,"rotation:x",1.3,0.7)
	tween.tween_property(chest,"position:y",1.25,0.7)
	tween.tween_property(self,"position:y",-7.0,1.3).set_delay(0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
