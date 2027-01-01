extends Node3D

const PERIOD := 5.5
var elapsed := 0.0
var active := false
var struck := false
@onready var gate := $"../Access"
@onready var player := $"../Player"
var lamps := StandardMaterial3D.new()
var haze := CPUParticles3D.new()
var label := Label3D.new()
var lamp := OmniLight3D.new()

func _ready() -> void:
	lamps.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for side in [-1,1]:
		var rail := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(11.8,0.018,0.07)
		mesh.material = lamps
		rail.mesh = mesh
		rail.position = Vector3(0,0.01,side*0.8)
		add_child(rail)
	haze.amount = 90
	haze.lifetime = 0.62
	haze.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	haze.emission_box_extents = Vector3(5.9,0.01,0.65)
	haze.gravity = Vector3(0,2,0)
	haze.direction = Vector3.UP
	haze.initial_velocity_min = 1.7
	haze.initial_velocity_max = 3.2
	var ice := BoxMesh.new()
	ice.size = Vector3(0.028,0.28,0.028)
	ice.material = lamps
	haze.mesh = ice
	haze.emitting = false
	add_child(haze)
	add_child(label)
	label.position = Vector3(0,2.15,0)
	label.font_size = 30
	add_child(lamp)
	lamp.position.y = 1.1
	lamp.omni_range = 4.8

func _physics_process(delta: float) -> void:
	visible = not gate.power.enabled and not gate.isolated
	if not visible:
		active = false
		haze.emitting = false
		return
	elapsed = fmod(elapsed+delta,PERIOD)
	active = elapsed >= 3.6
	if not active:
		struck = false
	elif not struck and absf(player.global_position.z-global_position.z) <= 0.8:
		struck = true
		player.take_damage(20)
	haze.emitting = active
	label.text = "Wait for the steam to clear" if active else "Cross now   %.1f s" % (3.6-elapsed)
	label.modulate = Color("ff5639") if active else Color("74f7ff")
	lamps.albedo_color = label.modulate
	lamp.light_color = label.modulate
	lamp.light_energy = 5.0 if active else 1.2
