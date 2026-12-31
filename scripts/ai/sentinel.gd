extends CharacterBody3D

signal destroyed

enum State { PATROL, DETECT, CHASE, CHARGE, RECOVER, HIT, DEAD }
@export var detection_range := 8.0
@export var attack_range := 3.8
@export var chase_speed := 2.55
@export var charge_time := 1.05
@export var cooldown := 1.45
@export var damage := 25
@export var radial := false
@export var tracking_seconds := 0.0
@export var debug_state := false
@onready var player := $"../Player"
@onready var chassis := $Chassis
@onready var home := global_position
@export var designation := "S-09"
@export var health := 125
@onready var max_health := health
var state := State.PATROL
var clock := 0.0
var lock := Vector3.ZERO
var patrol_side := 1
var exposed := false

func _ready() -> void:
	$"../Access".completed.connect(queue_free)
	enter(State.PATROL)
	$Debug.visible = OS.is_debug_build() and debug_state

func enter(next: State, duration := 0.0) -> void:
	state = next
	clock = duration
	$Debug.text = "%s   /   %.1f m" % [State.keys()[state], detection_range]

func clear_path(start: Vector3, end: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(start,end,1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()

func _physics_process(delta: float) -> void:
	if state == State.DEAD or player.health <= 0:
		return
	clock = maxf(0,clock - delta)
	var target: Vector3 = player.global_position + Vector3.UP * 1.12
	var eye := global_position + Vector3.UP * 1.7
	var gap := global_position.distance_to(player.global_position)
	exposed = gap <= detection_range and clear_path(eye,target)
	velocity = Vector3.ZERO
	match state:
		State.PATROL:
			if exposed:
				enter(State.DETECT,0.52)
			else:
				var goal := home + Vector3.RIGHT * patrol_side * 0.85
				if global_position.distance_to(goal) < 0.12:
					patrol_side *= -1
				velocity = global_position.direction_to(goal) * 0.72
		State.DETECT, State.RECOVER, State.HIT:
			if clock <= 0:
				enter(State.CHASE if exposed else State.PATROL)
		State.CHASE:
			if not exposed:
				enter(State.PATROL)
			elif gap <= attack_range:
				lock = target
				enter(State.CHARGE,charge_time)
			else:
				velocity = global_position.direction_to(player.global_position) * chase_speed
		State.CHARGE:
			if tracking_seconds > 0 and clock > charge_time - tracking_seconds and exposed:
				lock = target
			if clock <= 0:
				chassis.blast()
				enter(State.RECOVER,cooldown)
				var connects := gap <= attack_range if radial else target.distance_to(lock) < 0.84 and clear_path(eye,lock)
				if exposed and connects:
					player.take_damage(damage)
	var facing: Vector3 = lock if state == State.CHARGE else player.global_position
	if state == State.PATROL or (not exposed and state != State.CHARGE):
		facing = global_position + Vector3.BACK
	var offset := facing - global_position
	rotation.y = lerp_angle(rotation.y,atan2(offset.x,offset.z),minf(1,delta*9))
	move_and_slide()
	var charge := 1.0 - clock / charge_time if state == State.CHARGE else 0.0
	chassis.animate(delta,get_real_velocity().length(),charge,lock)

func take_damage(amount: int) -> void:
	if state == State.DEAD:
		return
	health = maxi(0,health - amount)
	if health == 0:
		enter(State.DEAD,1.6)
		collision_layer = 0
		$Hull.set_deferred("disabled",true)
		chassis.destroy()
		destroyed.emit()
		get_tree().create_timer(1.6,false).timeout.connect(queue_free)
	else:
		chassis.impact()
		if state != State.RECOVER:
			enter(State.HIT,0.22)
