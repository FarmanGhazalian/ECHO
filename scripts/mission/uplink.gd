extends "res://scripts/mission/access.gd"

signal changed
signal rotated(degrees: int)
const BEARING := 135
const INCOMING := ".--.."
var bearing := 0
var reply := ""
var decoding := false
var error_time := 0.0
var resumed := false
@onready var screen := $ReceiverUI/Receiver

func _ready() -> void:
	super._ready()
	power.position = Vector3(3,1,4)
	$Panel.position = Vector3(3,1,2.64)
	$Bearing.used.connect(_rotate)
	$Decoder.used.connect(_begin)
	$Bearing/Sign.font_size = 39
	$Decoder/Sign.font_size = 34
	$Decoder/Sign.position.y = 0.85
	$Power/Sign.font_size = 40
	screen.hide()
	refresh()

func linked() -> bool:
	return reply == INCOMING.reverse()

func refresh() -> void:
	$Bearing.enabled = power.enabled
	$Bearing/Sign.text = "%03d°   /   %d%%" % [bearing,100-abs(bearing-BEARING)/3]
	$Bearing/Sign.modulate = Color("7afcd2") if bearing == BEARING else Color("ffcc77")
	rotated.emit(bearing)
	$Decoder.enabled = not power.enabled and not linked()
	$Decoder/Sign.text = "DECODE" if not linked() else "CONNECTED"
	reader.enabled = linked()
	$Reader/Sign.text = "READY" if reader.enabled else "LOCKED"
	if power.enabled:
		objective.text = "Connect the east transmitter." if bearing == BEARING else route.initial_objective
	elif linked():
		objective.text = "Send the distress call at the lift reader."

func _rotate() -> void:
	bearing = (bearing + 45) % 360
	error_time = 0
	refresh()
	changed.emit()

func _restore() -> void:
	super._restore()
	$Bulkhead.open(0.0 if resumed else route.opening_seconds)
	refresh()

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	error_time = maxf(0,error_time-delta)
	if error_time > 0:
		prompt.text = "Carrier weak. Set the dish to %d°." % BEARING
	elif reader.has_overlapping_bodies() and not linked():
		prompt.text = "Decode the surface call first."
	else:
		for point in [$Bearing,$Decoder]:
			if point.available():
				prompt.text = "[E]   " + point.prompt

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if power.available() and bearing != BEARING:
			error_time = 2.4
			return
		for point in [$Bearing,$Decoder]:
			if point.available():
				get_viewport().set_input_as_handled()
				point.interact()
				return
	super._unhandled_input(event)

func _begin() -> void:
	decoding = true
	get_tree().paused = true
	screen.show()
	prompt.hide()
	$"../Archive/Display".hide()
	_update_screen(false)

func _close() -> void:
	decoding = false
	screen.hide()
	prompt.show()
	$"../Archive/Display".show()
	get_tree().paused = false
	refresh()

func _marks(code: String) -> String:
	return "    ".join(code.split("")).replace(".","●").replace("-","▬")

func _update_screen(wrong: bool) -> void:
	screen.get_node("Panel/Received").text = _marks(INCOMING)
	screen.get_node("Panel/Reply").text = _marks(reply.rpad(INCOMING.length(),"·"))
	screen.get_node("Panel/Status").text = "Mismatch. Start with the rightmost pulse." if wrong else "Return the five pulses in reverse order."

func handle_decoder(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game"):
		_close()
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var code: int = event.physical_keycode if event.physical_keycode else event.keycode
	if code not in [KEY_LEFT,KEY_RIGHT]:
		return
	var mark := "." if code == KEY_LEFT else "-"
	var wrong := not INCOMING.reverse().begins_with(reply+mark)
	reply = "" if wrong else reply+mark
	_update_screen(wrong)
	if linked():
		_close()
	changed.emit()
