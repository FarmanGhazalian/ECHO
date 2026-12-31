extends Node3D

signal fired

const WeaponSpec = preload("res://scripts/combat/weapon_spec.gd")
@export var spec: WeaponSpec = preload("res://data/weapons/k9.tres")
@onready var rounds := spec.capacity
@onready var reserve := spec.starting_reserve
var wait := 0.0
var loading := 0.0
var hit_time := 0.0
var effect := AudioStreamPlayer.new()

func _ready() -> void:
	# Short original noise burst for the prototype shot.
	var sample := AudioStreamWAV.new()
	var bytes := PackedByteArray()
	for i in 3200:
		bytes.append(int(randf_range(-92, 92) * exp(-i / 620.0)) & 255)
	sample.data = bytes
	sample.mix_rate = 22050
	effect.stream = sample
	effect.pitch_scale = spec.pitch
	add_child(effect)

func _physics_process(delta: float) -> void:
	wait = maxf(0, wait - delta)
	hit_time = maxf(0, hit_time - delta)
	if loading > 0:
		loading = maxf(0, loading - delta)
		if loading == 0:
			var amount := mini(spec.capacity - rounds, reserve)
			rounds += amount
			reserve -= amount

func reload() -> void:
	if loading == 0 and rounds < spec.capacity and reserve > 0:
		loading = spec.reload_seconds

func fire(camera: Camera3D) -> void:
	if wait > 0 or loading > 0 or rounds == 0:
		return
	rounds -= 1
	wait = spec.cooldown
	effect.play()
	fired.emit()
	var center := camera.get_viewport().get_visible_rect().size * 0.5
	var origin := camera.project_ray_origin(center)
	var forward := camera.project_ray_normal(center)
	_trace(origin,forward)
	for i in spec.pellets - 1:
		var offset := Vector2.RIGHT.rotated(TAU * i / (spec.pellets - 1)) * spec.spread
		_trace(origin,(forward + camera.global_basis * Vector3(offset.x,offset.y,0)).normalized())

func _trace(origin: Vector3, direction: Vector3) -> void:
	var end := origin + direction * spec.effective_range
	var space := get_world_3d().direct_space_state
	var sight := space.intersect_ray(PhysicsRayQueryParameters3D.create(origin, end, 5))
	# Check the weapon path too so the shoulder camera cannot shoot around cover.
	var destination: Vector3 = sight.get("position", end)
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(global_position,
			destination + global_position.direction_to(destination) * 0.05, 5))
	if hit and hit.collider.has_method("take_damage"):
		hit.collider.take_damage(spec.damage)
		hit_time = 0.16
