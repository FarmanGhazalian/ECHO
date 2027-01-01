extends Node3D

const Builder = preload("res://scripts/player/responder_mesh.gd")
var stance := preload("res://scripts/player/weapon_pose.gd").new()
var hips := Node3D.new()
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
@onready var follow_distance: float = $"../Pivot/Arm".spring_length
@onready var body: CharacterBody3D = get_parent()
@onready var boom: SpringArm3D = $"../Pivot/Arm"

func _ready() -> void:
	process_physics_priority = 2
	var builder := Builder.new()
	add_child(chest)
	add_child(hips)
	head = builder.torso(chest,hips)
	_contact_shadow()
	for side in 2:
		legs.append(builder.limb(self,false))
		arms.append(builder.limb(self,true))
	flash.light_color = Color("ffaf54")
	flash.omni_range = 1.6
	flash.visible = false
	add_child(flash)
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://assets/textures/flash.gdshader")
	var burst := QuadMesh.new()
	burst.size = Vector2(0.19,0.32)
	burst.material = glow
	for i in 2:
		var jet := MeshInstance3D.new()
		jet.mesh = burst
		jet.rotation = Vector3(PI/2,0,0)
		jet.rotate_z(PI/2*i)
		jet.position.z = -0.12
		flash.add_child(jet)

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
	cycle_length = lerpf(2.04,2.94,sprint) * (1.0 - 0.19*absf(travel.x)*raised)
	phase = fmod(phase + TAU * speed * delta / cycle_length,TAU)
	if speed > 0.05:
		var local := global_basis.inverse() * velocity.normalized()
		travel = travel.lerp(local,1.0-exp(-22.0*delta))
	breath += delta * 2.8
	boom.spring_length = follow_distance + 0.62 * sprint * (1 - raised)
	_pose_body()
	var pitch := boom.rotation.x
	if weapon:
		stance.update(weapon,chest.transform*Vector3(0.223,0.49,0),pitch,raised,sprint,kick)
		weapon.transform = stance.pose
	for i in 2:
		_step(i)
		_reach(i)
	flash.visible = kick > 0.65
	flash.light_energy = kick*kick*4.8
	if weapon:
		flash.basis = weapon.basis
		flash.position = weapon.position + weapon.basis * Vector3(0,0,-weapon.get("spec").muzzle_distance)
		if not stance.long_gun:
			weapon.get_node("Slide").position.z = -0.09 + kick*kick*0.04
	kick = maxf(0,kick - delta * 7.5)

func _pose_body() -> void:
	var weight := cos(phase - 1.25) * stride
	var twist := cos(phase - 0.18) * stride * -travel.z
	var bob := stride * lerpf(0.019,0.035,sprint) * cos(phase*2 - 2.55 + sprint*1.6)
	hips.position = Vector3(-0.026*weight,0.944+bob-0.037*stride-0.035*raised,0)
	hips.rotation = Vector3(0.0,-0.115*twist,0.052*weight)
	chest.position = hips.position + Vector3(0.007*weight,sin(breath)*0.004,kick*0.014)
	var brace := -0.34 if weapon and weapon.get("spec").muzzle_distance > 0.4 else -0.15
	var lean := -0.046 - stride*0.045 - sprint*0.19
	chest.rotation = Vector3(lean + kick*0.048,lerpf(0.137*twist,brace,raised),-0.035*weight)
	head.rotation = Vector3(-0.89*lean+boom.rotation.x*raised*0.61,-chest.rotation.y*0.89,-chest.rotation.z*0.72)
	head.position.x = 0.038*raised
	head.position.z = -0.025 - 0.026*raised

func _step(i: int) -> void:
	var side := 2 * i - 1
	var cycle := fposmod(phase / TAU + i*0.5,1.0)
	# The planted boot moves back exactly as far as the hips move forward.
	var contact := lerpf(0.424,0.286,sprint)
	var distance := cycle_length * contact
	var offset := distance*0.5 - cycle*cycle_length
	var lift := 0.0
	var roll := 0.0
	if cycle > contact:
		var swing := (cycle-contact)/(1.0-contact)
		# Toe-off trails the hip, then the knee leads into heel strike.
		offset = distance*(smoothstep(0.0,1.0,swing)-0.5) - sin(TAU*swing)*(0.044+0.10*sprint)
		lift = sin(PI*swing)*(0.126+sprint*0.224)*(1.25-0.5*swing)
		roll = sin(PI*swing)*(-0.62-sprint*0.86+0.95*swing)
	var hip := hips.transform * Vector3(side*0.096,0,0)
	var width := 0.125-0.035*stride+raised*(0.05+0.066*absf(travel.x)*stride)
	var foot := Vector3(side*width,0.091+lift*stride,0)
	# Shorten lateral reach so the boots never swap sides during strafing.
	var step := travel*offset*stride
	step.x *= lerpf(1.0,0.31,raised)
	foot += step
	foot.z += side*0.10*raised*(1.0-stride*absf(travel.z))
	_solve(legs[i],hip,foot,Vector3(0.125*side,0,-1),0.462)
	legs[i][2].rotation.x = roll*stride*(-travel.z)
	legs[i][2].rotation.y = -side*0.09

func _reach(i: int) -> void:
	var side := 2*i-1
	var shoulder := chest.transform * Vector3(side*0.223,0.49,0)
	var swing := cos(phase-0.13) * side * stride * -travel.z
	var hand := shoulder + Vector3(side*0.072,-0.59+swing*swing*0.09+sprint*0.155,-0.055-swing*(0.245+sprint*0.085)-sprint*0.096)
	var wrist := -0.24+swing*0.25
	if weapon:
		var grip := 1.0 if i == 1 or stance.long_gun else maxf(smoothstep(0.04,0.8,raised),stance.reload_weight)
		hand = hand.lerp(stance.hand(i),grip)
		wrist = lerpf(wrist,stance.pitch,grip)
	_solve(arms[i],shoulder,hand,Vector3(side*0.39,-1,0.74),0.324)
	arms[i][2].rotation = Vector3(wrist,0,0)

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
