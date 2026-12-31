extends "res://scripts/mission/access.gd"

signal changed
var levels := [0,0]
var isolated := false
var feedback := ""
var timer := 0.0
var resumed := false
@onready var valves := [$Inlet,$Outlet]
@onready var beds := [$Bed1,$Bed2,$Bed3]

func _ready() -> void:
	super._ready()
	power.position = Vector3(0,1,3.4)
	$Panel.position = Vector3(-2,1,2.35)
	for i in 2:
		valves[i].used.connect(_turn.bind(i))
	for i in 3:
		beds[i].used.connect(_isolate.bind(i))
		beds[i].prompt = "Isolate bed 0%d" % (i+1)
		beds[i].get_node("Sign").text = "BED  0%d" % (i+1)
		beds[i].get_node("Sign").font_size = 36
		beds[i].get_node("Sign").position.y = 0.55
	_refresh()

func _refresh() -> void:
	for i in 2:
		var nameplate := "IN" if i == 0 else "OUT"
		valves[i].enabled = power.enabled
		valves[i].prompt = "Adjust " + nameplate
		var sign: Label3D = valves[i].get_node("Sign")
		sign.font_size = 39
		sign.text = "%s    %d BAR" % [nameplate,levels[i]]
		sign.modulate = Color("74f4c3") if levels[i] == [2,1][i] else Color("ffbc67")
	if power.enabled:
		objective.text = "Seal the circuit at the centre hatch." if levels == [2,1] else route.initial_objective
	for bed in beds:
		bed.enabled = not power.enabled and not isolated
	reader.enabled = isolated
	$Reader/Sign.text = "READY" if isolated else "LOCKED"
	if isolated:
		$Bed3/Sign.text = "ISOLATED"
		objective.text = "Release the lift to Communications."

func _turn(i: int) -> void:
	levels[i] = (levels[i]+1)%3
	timer = 0
	_refresh()
	changed.emit()

func _isolate(i: int) -> void:
	if i != 2:
		_feedback("Life signs detected. Check the occupancy board.")
		beds[i].enabled = true
		return
	isolated = true
	timer = 0
	_refresh()
	changed.emit()

func _feedback(message: String) -> void:
	feedback = message
	timer = 2.0

func _restore() -> void:
	super._restore()
	$Power/Sign.text = ""
	$Bulkhead.open(0.0 if resumed else route.opening_seconds)
	_refresh()

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	timer = maxf(0,timer-delta)
	if timer > 0:
		prompt.text = feedback
	elif reader.has_overlapping_bodies() and not isolated:
		prompt.text = "Isolate the empty bed first."
	else:
		for point in valves + beds:
			if point.available():
				prompt.text = "[E]   " + point.prompt

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if power.available() and levels != [2,1]:
			_feedback("Pressure mismatch. Check the hatch chart.")
			return
		for point in valves + beds:
			if point.available():
				get_viewport().set_input_as_handled()
				point.interact()
				return
	super._unhandled_input(event)
