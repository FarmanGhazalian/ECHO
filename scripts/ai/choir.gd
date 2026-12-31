extends StaticBody3D

signal milestone
signal defeated

enum State { DORMANT, REST, WINDUP, IMPACT, BREAK, DEAD }
const MAX_HP := 960
const HALF := 480
const LANE := 1.35
const RADIUS := 2.65
var health := MAX_HP
var state := State.DORMANT
var remaining := 0.0
var duration := 0.0
var aimed := Vector3.ZERO
var circle := false
var attack := 0
var minion: CharacterBody3D
@onready var player := $"../Player"
@onready var body := $Body
@onready var warning := $Warning

func _ready() -> void:
	warning.hide()
	warning.top_level = true

func enter(next: State, seconds: float) -> void:
	state = next
	remaining = seconds
	duration = seconds

func restore(hp: int, awake: bool, guard: int) -> void:
	health = hp
	if hp == 0:
		_disable()
		body.hide()
	elif awake:
		_summon(guard)
		enter(State.REST,2.2)
		attack = 0

func _summon(hp: int) -> void:
	if is_instance_valid(minion):
		minion.queue_free()
	if hp == 0:
		return
	var second := health <= HALF
	var scene := preload("res://scenes/enemies/spitter.tscn") if second else preload("res://scenes/enemies/ripper.tscn")
	minion = scene.instantiate()
	minion.position = Vector3(4.6,0,-0.9) if second else Vector3(-4.8,0,2.2)
	minion.health = hp
	get_parent().add_child(minion)
	minion.destroyed.connect(_guard_down)

func _guard_down() -> void:
	milestone.emit()

func guard_health() -> int:
	return minion.health if is_instance_valid(minion) and not minion.is_queued_for_deletion() else 0

func _wake() -> void:
	restore(MAX_HP,true,75)

func _physics_process(delta: float) -> void:
	if state == State.DEAD or player.health <= 0:
		return
	if state == State.DORMANT and player.position.z < 9:
		_wake()
		milestone.emit()
	remaining = maxf(0,remaining-delta)
	if remaining == 0:
		match state:
			State.REST:
				_telegraph()
			State.WINDUP:
				_strike()
			State.IMPACT:
				warning.hide()
				enter(State.REST,1.15 if health <= HALF else 1.65)
			State.BREAK:
				enter(State.REST,0.85)
	var charge := 1.0 - remaining/duration if state == State.WINDUP else 0.0
	if state == State.WINDUP:
		warning.material_override.albedo_color.a = 0.19+0.35*charge
	body.pose(delta,charge,state == State.IMPACT,health <= HALF,player.position)

func _telegraph() -> void:
	aimed = player.global_position
	circle = health <= HALF and attack % 2 == 0
	attack += 1
	if circle:
		var disc := CylinderMesh.new()
		disc.top_radius = RADIUS
		disc.bottom_radius = RADIUS
		disc.height = 0.035
		warning.mesh = disc
		warning.global_position = Vector3(aimed.x,0.04,aimed.z)
	else:
		var stripe := BoxMesh.new()
		stripe.size = Vector3(LANE*2,0.035,30)
		warning.mesh = stripe
		warning.global_position = Vector3(aimed.x,0.04,3)
	warning.material_override.albedo_color = Color("ff6c14") if circle else Color("ff1536")
	warning.show()
	enter(State.WINDUP,1.55 if circle else (1.0 if health <= HALF else 1.4))

func in_danger() -> bool:
	var delta_pos: Vector3 = player.global_position - aimed
	return Vector2(delta_pos.x,delta_pos.z).length() <= RADIUS if circle else absf(delta_pos.x) <= LANE

func _strike() -> void:
	enter(State.IMPACT,0.28)
	warning.material_override.albedo_color = Color(1,0.65,0.25,0.84)
	body.strike(aimed, circle)
	if in_danger():
		player.take_damage(40 if circle else 30)

func take_damage(amount: int) -> void:
	if state in [State.DORMANT,State.BREAK,State.DEAD]:
		return
	var first := health > HALF
	health = maxi(HALF if first else 0,health-amount)
	body.hit()
	if first and health == HALF:
		warning.hide()
		enter(State.BREAK,2.1)
		attack = 0
		_summon(100)
		player.health = maxi(player.health,65)
		milestone.emit()
	elif health == 0:
		_disable()
		body.collapse()
		defeated.emit()

func _disable() -> void:
	enter(State.DEAD,0)
	_summon(0)
	warning.hide()
	collision_layer = 0
	$Heart.collision_layer = 0
	$Hull.set_deferred("disabled",true)
	$Heart/Shape.set_deferred("disabled",true)
