extends Node3D

# The shared security AI listens for this signal on its sibling Access.
signal completed
signal cleared

const LIMIT := 3
const BOSSES := [preload("res://scenes/enemies/choir.tscn"),preload("res://scenes/enemies/aegis.tscn")]
const UNITS := [
	preload("res://scenes/enemies/ripper.tscn"),
	preload("res://scenes/enemies/scout.tscn"),
	preload("res://scenes/enemies/spitter.tscn"),
	preload("res://scenes/enemies/warden.tscn"),
	preload("res://scenes/enemies/flicker.tscn"),
	preload("res://scenes/enemies/prism.tscn"),
	preload("res://scenes/enemies/bastion.tscn"),
	preload("res://scenes/enemies/custodian.tscn")
]
var wave := 0
var victories := 0
var kills := 0
var points := 0
var elapsed := 0.0
var countdown := 4.0
var pending := 0
var delay := 0.0
var enemies: Array[Node3D] = []
var boss: StaticBody3D
@onready var hero := $"../Player"

func score() -> int:
	return points + int(elapsed)

func clock_text() -> String:
	return "%02d:%02d" % [int(elapsed)/60,int(elapsed)%60]

func boss_wave(number: int) -> bool:
	return number%3 == 0

func _physics_process(delta: float) -> void:
	if hero.health <= 0:
		return
	if wave > 0:
		elapsed += delta
	if countdown > 0:
		countdown = maxf(0,countdown-delta)
		if countdown == 0:
			_start()
		return
	delay = maxf(0,delay-delta)
	if pending > 0 and enemies.size() < LIMIT and delay == 0:
		_spawn()

func _start() -> void:
	wave += 1
	if boss_wave(wave):
		boss = BOSSES[(wave/3-1)%2].instantiate()
		if hero.position.z < 3:
			boss.position = Vector3(0,0,11)
			boss.rotation.y = PI
		else:
			boss.position = Vector3(0,0,-5)
		get_parent().add_child(boss)
		boss.defeated.connect(_down.bind(boss))
		boss.milestone.connect(_guard)
		enemies.append(boss)
		boss._wake()
		_guard()
	else:
		pending = mini(8,2+wave/2)
		_spawn()

func _guard() -> void:
	if boss.guard_health() > 0:
		var guard = boss.minion
		guard.detection_range = 40
		guard.position = _point()
		guard.home = guard.position
		guard.destroyed.connect(_guard_down)

func _guard_down() -> void:
	kills += 1
	points += 100

func _point() -> Vector3:
	var best := Vector3.ZERO
	var distance := -1.0
	for marker in get_children():
		var at: Vector3 = marker.position
		var space: float = hero.position.distance_to(at)
		for enemy in enemies:
			space = minf(space,enemy.position.distance_to(at))
		if space > distance:
			distance = space
			best = at
	return best

func _spawn() -> void:
	var available := mini(UNITS.size(),wave+1)
	var index := (wave-1+pending-1)%available
	var unit = UNITS[index].instantiate()
	unit.position = _point()
	unit.detection_range = 40
	var tier := mini(6,(wave-1)/3)
	unit.health += tier*10
	unit.damage += tier*2
	unit.chase_speed *= 1.0+tier*0.05
	get_parent().add_child(unit,true)
	enemies.append(unit)
	unit.destroyed.connect(_down.bind(unit))
	pending -= 1
	delay = maxf(0.8,1.65-wave*0.07)

func _down(unit: Node3D) -> void:
	enemies.erase(unit)
	kills += 1
	points += 1000 if unit == boss else 100
	if unit == boss:
		get_tree().create_timer(2.1,false).timeout.connect(unit.queue_free)
		boss = null
	if pending == 0 and enemies.is_empty():
		victories += 1
		points += 250
		countdown = 7.0
		cleared.emit()
