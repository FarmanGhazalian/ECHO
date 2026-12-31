extends Node3D

@export var airborne := false
@export var heavy := false
var hover := 0.0

@onready var torso := Node3D.new()
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
@onready var light := OmniLight3D.new()
@onready var beam := MeshInstance3D.new()
var phase := 0.0
var hit := 0.0
var pulse := 0.0
@onready var sound := AudioStreamPlayer3D.new()
var plates := {}

func plate(parent: Node3D, size: Vector3, at: Vector3, tile: Vector2, roll := 0.0) -> void:
	var key := [size,tile]
	if not plates.has(key):
		var box := BoxMesh.new()
		box.size = size
		box.subdivide_width = 5
		box.subdivide_height = 5
		box.subdivide_depth = 5
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://assets/textures/sentinel.gdshader")
		mat.set_shader_parameter("atlas",preload("res://assets/textures/sentinel.png"))
		mat.set_shader_parameter("extents",size * 0.5)
		mat.set_shader_parameter("tile",tile)
		box.material = mat
		plates[key] = box
	var piece := MeshInstance3D.new()
	piece.mesh = plates[key]
	piece.position = at
	piece.rotation.z = roll
	parent.add_child(piece)

func _ready() -> void:
	add_child(torso)
	plate(torso,Vector3(0.56,0.58,0.49),Vector3(0,-0.38,0),Vector2.DOWN)
	plate(torso,Vector3(0.96,0.83,0.68),Vector3.ZERO,Vector2.ZERO)
	plate(torso,Vector3(0.52,0.22,0.51),Vector3(0,0.39,0.06),Vector2.ONE)
	for side in [-1,1]:
		if airborne:
			plate(torso,Vector3(0.85,0.16,0.48),Vector3(side*0.65,0.12,0),Vector2.RIGHT,side*0.25)
			plate(torso,Vector3(0.32,0.52,0.74),Vector3(side*0.84,0,0),Vector2.ONE)
			plate(torso,Vector3(0.22,0.14,0.5),Vector3(side*0.84,-0.29,0),Vector2.DOWN)
			continue
		if heavy:
			plate(torso,Vector3(0.55,0.76,0.65),Vector3(side*0.56,0.32,-0.16),Vector2.RIGHT,-side*0.3)
		var leg := Node3D.new()
		add_child(leg)
		legs.append(leg)
		leg.position = Vector3(side*0.25,1.09,0)
		plate(leg,Vector3(0.31,0.56,0.34),Vector3(0,-0.23,0.04),Vector2.DOWN)
		plate(leg,Vector3(0.36,0.6,0.43),Vector3(side*0.047,-0.69,0.09),Vector2.ONE)
		plate(leg,Vector3(0.42,0.22,0.63),Vector3(side*0.047,-0.98,0.17),Vector2.DOWN)
		var arm := Node3D.new()
		torso.add_child(arm)
		arms.append(arm)
		arm.position = Vector3(side*0.58,0.15,0)
		arm.rotation.z = side * 0.27
		plate(arm,Vector3(0.32,0.82,0.33),Vector3(0,-0.25,0),Vector2.DOWN)
		plate(arm,Vector3(0.53,0.46,0.68),Vector3(0,0.01,0),Vector2.RIGHT,-side*0.53)
		plate(arm,Vector3(0.38,0.55,0.48),Vector3(0,-0.72,0.12),Vector2.ONE)
		for claw in [-1,1]:
			plate(arm,Vector3(0.095,0.29,0.15),Vector3(claw*0.1,-1.07,0.2),Vector2.DOWN,-claw*0.32)
	add_child(light)
	light.light_color = Color("ff2315")
	if airborne:
		light.light_color = Color("ff900e")
	light.omni_range = 4.5
	light.position = Vector3(0,1.75,0.62)
	beam.mesh = BoxMesh.new()
	var red := StandardMaterial3D.new()
	red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	red.albedo_color = Color("ff392d")
	beam.material_override = red
	beam.hide()
	add_child(beam)
	add_child(sound)
	var wave := AudioStreamWAV.new()
	var bytes := PackedByteArray()
	for i in 9000:
		var t := i / 22050.0
		bytes.append(int((sin(t * 850 / (1 + 6*t))*65 + randf_range(-53,53))*exp(-9*t)) & 255)
	wave.data = bytes
	wave.mix_rate = 22050
	sound.stream = wave

func animate(delta: float, speed: float, charge: float, target: Vector3) -> void:
	phase += delta * 4.1 * speed
	hit = maxf(0,hit-delta)
	pulse = maxf(0,pulse-delta)
	var step := sin(phase) * minf(speed*0.18,0.4)
	torso.position.y = 1.65 + absf(step)*0.12
	torso.rotation.x = -hit * 0.9 + charge * 0.18
	if airborne:
		hover += delta * 3.8
		torso.position.y += sin(hover) * 0.1
		torso.rotation.z = sin(hover * 0.5) * 0.12
	for i in legs.size():
		legs[i].rotation.x = step * (2*i-1)
		arms[i].rotation.x = -legs[i].rotation.x - charge * 1.18
	light.light_energy = 1.5 + charge*10 + hit*36 + pulse*65
	beam.visible = charge > 0 or pulse > 0
	if beam.visible:
		var start := Vector3(0,1.74,0.35)
		var end := to_local(target)
		var width := 0.085 if pulse > 0 else 0.009
		beam.position = (start+end)*0.5
		beam.basis = Basis.looking_at(end-start,Vector3.UP).scaled_local(Vector3(width,width,start.distance_to(end)))

func blast() -> void:
	pulse = 0.12
	sound.pitch_scale = 1.2
	sound.play()

func sparks(count: int) -> void:
	var burst := CPUParticles3D.new()
	burst.emitting = false
	burst.one_shot = true
	burst.amount = count
	burst.lifetime = 0.44
	burst.explosiveness = 1.0
	burst.direction = Vector3(0,1,0.7)
	burst.spread = 82
	burst.initial_velocity_min = 1.8
	burst.initial_velocity_max = 5.0
	burst.gravity = Vector3.DOWN * 10
	var spark := BoxMesh.new()
	spark.size = Vector3(0.022,0.067,0.022)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("ffcd65")
	spark.material = material
	burst.mesh = spark
	burst.position = Vector3(0,1.68,0.38)
	add_child(burst)
	burst.finished.connect(burst.queue_free)
	burst.emitting = true

func impact() -> void:
	sparks(10)
	hit = 0.18
	beam.hide()

func destroy() -> void:
	sparks(42)
	sound.pitch_scale = 0.56
	sound.play()
	beam.hide()
	light.light_energy = 22
	var tween := create_tween().set_parallel()
	tween.tween_property(light,"light_energy",0.0,0.45)
	tween.tween_property(torso,"rotation:x",1.45,0.5)
	tween.tween_property(torso,"position:y",0.42,0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for leg in legs:
		tween.tween_property(leg,"rotation:x",1.4,0.49)
		tween.tween_property(leg,"position:y",0.26,0.49)
