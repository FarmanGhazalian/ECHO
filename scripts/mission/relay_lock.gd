extends "res://scripts/mission/access.gd"

signal sequence_changed
const ORDER := [2, 1, 3]
var step := 0
var error_time := 0.0
var restored := false
@onready var relays := [$Relay1, $Relay2, $Relay3]

func _ready() -> void:
	super._ready()
	power.position = Vector3(-2.7,1,3.4)
	$Panel.position = Vector3(-2.7,1,2.36)
	$Cell/Sign.text = "CELL"
	$Cell.used.connect(_take_cell)
	for i in relays.size():
		var relay = relays[i]
		relay.prompt = "Pulse relay %d" % (i+1)
		relay.used.connect(_pulse.bind(i+1))
		relay.get_node("Sign").font_size = 32
		relay.get_node("Sign").position.y = 0.66
	_show_order()

func _take_cell() -> void:
	$Cell.enabled = false
	$Cell.hide()
	objective.text = "Install the cell at the socket by the bulkhead."

func restore_lock(collected: bool, powered: bool, count: int) -> void:
	if collected:
		$Cell.used.emit()
	step = count
	restored = powered

func _restore() -> void:
	super._restore()
	$Bulkhead.open(0.0 if restored else route.opening_seconds)
	_show_order()

func _show_order() -> void:
	for i in relays.size():
		var done := ORDER.find(i+1) < step
		relays[i].enabled = not done
		var sign: Label3D = relays[i].get_node("Sign")
		sign.text = "0%d   /   %s" % [i+1, "SYNC" if done else "PULSE"]
		sign.modulate = Color("65facc") if done else Color("ffcb7a")
	reader.enabled = step == ORDER.size()
	$Reader/Sign.text = "READY" if reader.enabled else "LOCKED"
	if reader.enabled:
		objective.text = "Release the containment lift."
	elif not power.enabled:
		objective.text = route.powered_objective + "   %d / 3" % step

func _pulse(number: int) -> void:
	if number == ORDER[step]:
		step += 1
		error_time = 0
	else:
		step = 0
		error_time = 2.5
	_show_order()
	sequence_changed.emit()

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	error_time = maxf(0, error_time - delta)
	if power.available() and $Cell.enabled:
		prompt.text = "Missing cell   /   Search the left bay"
	elif $Cell.available():
		prompt.text = "[E]   " + $Cell.prompt
	elif not power.enabled and step < ORDER.size():
		if reader.has_overlapping_bodies():
			prompt.text = route.locked_hint
		for relay in relays:
			if relay.available():
				prompt.text = "[E]   " + relay.prompt
	if error_time > 0:
		prompt.text = "Sequence reset   /   Start with 02"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if power.available() and $Cell.enabled:
			return
		for point in [$Cell, $Relay1, $Relay2, $Relay3]:
			if point.available() and (point == $Cell or not power.enabled):
				get_viewport().set_input_as_handled()
				point.interact()
				return
	super._unhandled_input(event)
