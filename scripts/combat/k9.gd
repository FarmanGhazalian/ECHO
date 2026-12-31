extends Node3D

signal fired

@export var capacity := 8
@export var damage := 25
@export var cooldown := 0.24
@export var reload_seconds := 1.2
@export var effective_range := 45.0
@onready var rounds := capacity
var reserve := 8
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
	add_child(effect)

func _physics_process(delta: float) -> void:
	wait = maxf(0, wait - delta)
	hit_time = maxf(0, hit_time - delta)
	if loading > 0:
		loading = maxf(0, loading - delta)
		if loading == 0:
			var amount := mini(capacity - rounds, reserve)
			rounds += amount
			reserve -= amount

func reload() -> void:
	if loading == 0 and rounds < capacity and reserve > 0:
		loading = reload_seconds

func fire(camera: Camera3D) -> void:
	if wait > 0 or loading > 0 or rounds == 0:
		return
	rounds -= 1
	wait = cooldown
	effect.play()
	fired.emit()
	var center := camera.get_viewport().get_visible_rect().size * 0.5
	var origin := camera.project_ray_origin(center)
	var end := origin + camera.project_ray_normal(center) * effective_range
	var space := get_world_3d().direct_space_state
	var sight := space.intersect_ray(PhysicsRayQueryParameters3D.create(origin, end, 5))
	# Check the weapon path too so the shoulder camera cannot shoot around cover.
	var destination: Vector3 = sight.get("position", end)
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(global_position,
			destination + global_position.direction_to(destination) * 0.05, 5))
	if hit and hit.collider.has_method("take_damage"):
		hit.collider.take_damage(damage)
		hit_time = 0.16
