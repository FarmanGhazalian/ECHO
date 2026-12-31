extends "res://scripts/ai/choir.gd"

const TOTAL := 1440
var crossing := false

func _ready() -> void:
	super._ready()
	health = TOTAL
	$Cross.top_level = true
	$Cross.hide()
	$Cross.mesh = BoxMesh.new()
	$Cross.mesh.size = Vector3(16,0.034,LANE*2)

func stage() -> int:
	return 1 if health > MAX_HP else (2 if health > HALF else 3)

func _wake() -> void:
	restore(TOTAL,true,0)

func enter(next: State, seconds: float) -> void:
	super.enter(next,seconds)
	if next != State.WINDUP and next != State.IMPACT:
		$Cross.hide()

func _telegraph() -> void:
	super._telegraph()
	crossing = stage() == 3 and not circle
	if stage() == 2 and attack%2 == 1:
		circle = true
		var disc := CylinderMesh.new()
		disc.top_radius = RADIUS
		disc.bottom_radius = RADIUS
		disc.height = 0.035
		warning.mesh = disc
		warning.global_position = Vector3(aimed.x,0.04,aimed.z)
		warning.material_override.albedo_color = Color("b83bff")
		enter(State.WINDUP,1.4)
	if crossing:
		$Cross.global_position = Vector3(0,0.04,aimed.z)
		$Cross.show()
		enter(State.WINDUP,1.28)

func in_danger() -> bool:
	return super.in_danger() or (crossing and absf(player.position.z-aimed.z) <= LANE)

func take_damage(amount: int) -> void:
	if state in [State.DORMANT,State.BREAK,State.DEAD]:
		return
	var boundary := (3-stage())*HALF
	health = maxi(boundary,health-amount)
	body.hit()
	if health == 0:
		_disable()
		body.collapse()
		defeated.emit()
	elif health == boundary:
		warning.hide()
		enter(State.BREAK,2.1)
		attack = 1 if stage() == 3 else 0
		_summon(75 if stage() == 2 else 100)
		player.health = maxi(65,player.health)
		milestone.emit()
