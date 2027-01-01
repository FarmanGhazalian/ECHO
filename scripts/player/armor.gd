extends Node3D

const Builder = preload("res://scripts/player/responder_mesh.gd")
var chest := Node3D.new()
var head: Node3D
var legs: Array = []
var arms: Array = []
var weapon: Node3D
var aiming := false
var raised := 0.0
var travel := Vector3.FORWARD
var cycle_length := 2.04
var stride := 0.0
var sprint := 0.0
var phase := 0.0
var breath := 0.0
var kick := 0.0
var flash := OmniLight3D.new()
var flare := MeshInstance3D.new()
@onready var follow_distance: float = $"../Pivot/Arm".spring_length
@onready var body: CharacterBody3D = get_parent()
@onready var boom: SpringArm3D = $"../Pivot/Arm"

func _ready() -> void:
	process_physics_priority = 2
	var builder := Builder.new()
	add_child(chest)
	head = builder.torso(chest)
	_contact_shadow()
	for side in 2:
		legs.append(builder.limb(self,false))
		arms.append(builder.limb(self,true))
	flash.light_color = Color("ffaf54")
	flash.omni_range = 1.6
	flash.visible = false
	add_child(flash)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color("fff1b5")
	var burst := SphereMesh.new()
	burst.radial_segments = 8
	burst.rings = 4
	burst.material = glow
	flare.mesh = burst
	flare.scale = Vector3(0.11,0.055,0.18)
	flash.add_child(flare)

func _contact_shadow() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.1,1.46)
	var shade := ShaderMaterial.new()
	shade.shader = preload("res://assets/textures/contact.gdshader")
	plane.material = shade
	var shadow := MeshInstance3D.new()
	shadow.mesh = plane
	shadow.position.y = 0.031
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shadow)

func recoil() -> void:
	kick = 1.0

func _physics_process(delta: float) -> void:
	var velocity := body.get_real_velocity()
	velocity.y = 0
	var speed := velocity.length()
	stride = move_toward(stride, minf(speed / 2.5,1), delta * 8)
	sprint = move_toward(sprint, clampf((speed - 3.23) / 2.77,0,1), delta * 6)
	raised = move_toward(raised, float(aiming), delta * 7)
	cycle_length = lerpf(2.04,2.94,sprint)
	phase = fmod(phase + TAU * speed * delta / cycle_length,TAU)
	if speed > 0.05:
		var local := global_basis.inverse() * velocity.normalized()
		travel = travel.lerp(local,1.0-exp(-22.0*delta))
	breath += delta * 2.8
	boom.spring_length = follow_distance + 0.62 * sprint * (1 - raised)
	var bob := stride * (0.018 + sprint * 0.013) * cos(phase * 2 - 2.45)
	chest.position = Vector3(-0.024 * cos(phase-1.3) * stride,0.95 + bob - 0.041 * stride - 0.038 * raised + sin(breath) * 0.004,0)
	chest.rotation = Vector3(-0.055 - sprint * 0.22,0.12 * cos(phase) * stride * -travel.z * (1-raised) - raised * 0.19,0.025 * cos(phase-1.3) * stride)
	var pitch := boom.rotation.x
	head.rotation = Vector3(-chest.rotation.x + pitch * raised * 0.55, -chest.rotation.y, -chest.rotation.z)
	for i in 2:
		_step(i)
		_reach(i,pitch)
	flash.visible = kick > 0.65
	if weapon:
		flash.basis = weapon.basis
		flash.position = weapon.position + weapon.basis * Vector3(0,0,-weapon.get("spec").muzzle_distance)
		weapon.get_node("Slide").position.z = -0.09 + kick * 0.04
	kick = maxf(0,kick - delta * 7.5)

func _step(i: int) -> void:
	var side := 2 * i - 1
	var cycle := fposmod(phase / TAU + i*0.5,1.0)
	# The planted boot moves back exactly as far as the hips move forward.
	var stance := lerpf(0.424,0.286,sprint)
	var distance := cycle_length * stance
	var offset := distance*0.5 - cycle*cycle_length
	var lift := 0.0
	var roll := 0.0
	if cycle > stance:
		var swing := (cycle-stance)/(1.0-stance)
		offset = distance*(smoothstep(0.0,1.0,swing)-0.5)
		lift = sin(PI*swing)*(0.14+sprint*0.21)*(1.25-0.5*swing)
		roll = sin(PI*swing)*(-0.31-sprint*0.48+0.5*swing)
	var hip := chest.position + Vector3(side*0.096,0,0)
	var foot := Vector3(side*(0.125-0.035*stride+0.05*raised),0.091+lift*stride,0)
	foot += travel*offset*stride
	foot.z += side*0.1*raised*(1.0-stride)
	_solve(legs[i],hip,foot,Vector3(0.125*side,0,-1),0.462)
	legs[i][2].rotation.x = roll*stride*(-travel.z)
	legs[i][2].rotation.y = -side*0.09

func _reach(i: int, pitch: float) -> void:
	var side := 2 * i - 1
	var shoulder := chest.transform * Vector3(side * 0.223,0.49,0)
	var swing := cos(phase-0.13) * side * stride * -travel.z
	var hand := shoulder + Vector3(side * 0.072,-0.59 + swing*swing*0.09 + sprint*0.155,-0.055 - swing*(0.245+sprint*0.085) - sprint*0.096)
	var line := Vector3.FORWARD.rotated(Vector3.RIGHT, pitch)
	var grip := Vector3(0.102,1.435,0) + line * (0.56 - kick * 0.065)
	grip += Vector3(side * 0.038,0.045 * kick,-0.025 if i == 0 else 0.0)
	if weapon and weapon.get("spec").muzzle_distance > 0.4:
		grip -= line * (0.31 if i == 1 else 0.01)
		if i == 0:
			grip.y += 0.04
	hand = hand.lerp(grip,raised)
	_solve(arms[i],shoulder,hand,Vector3(side * 0.44,-1,0.84),0.316)
	var palm: Node3D = arms[i][2]
	palm.rotation.x = lerpf(-0.24 + swing*0.25,pitch + kick * 0.22,raised)
	if i == 1 and weapon:
		weapon.basis = palm.basis.rotated(Vector3.RIGHT, -0.78 * (1.0 - raised))
		weapon.position = palm.position + palm.basis * Vector3(0,0.105,-0.025)

# Analytic two-link solve. The pole selects a natural elbow or knee bend.
func _solve(chain: Array, start: Vector3, target: Vector3, pole: Vector3, length: float) -> void:
	var axis := start.direction_to(target)
	var half := minf(start.distance_to(target) * 0.5,length - 0.0001)
	var bend := pole.slide(axis).normalized() * sqrt(length * length - half * half)
	var joint := start + axis * half + bend
	var end := start + axis * half * 2
	chain[0].transform = Transform3D(Basis(Quaternion(Vector3.DOWN,start.direction_to(joint))),start)
	chain[1].transform = Transform3D(Basis(Quaternion(Vector3.DOWN,joint.direction_to(end))),joint)
	chain[2].position = end
