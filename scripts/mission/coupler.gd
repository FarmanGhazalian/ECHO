extends "res://scripts/mission/access.gd"

signal changed
const FULL := 511
const START := 184
const TARGET := 6 # Three base-four digits, least significant first.
var cells := START
var rings := 0
var viewing := false
var cursor := 0
var adjusting := false
@onready var display := $Coupling/Panel

func _ready() -> void:
	super._ready()
	power.position = Vector3(3,1,-2)
	$Panel.position = Vector3(3,1,-3.1)
	$Power/Sign.font_size = 36
	$Grid/Sign.font_size = 36
	refresh()

func refresh() -> void:
	$Grid.enabled = cells != FULL
	$Grid/Sign.text = "GRID" if $Grid.enabled else "ONLINE"
	if power.enabled:
		objective.text = route.initial_objective if $Grid.enabled else "Match the phase rings at the right console."
		$Power/Sign.text = "LOCKED" if $Grid.enabled else "PHASE"

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if $Grid.available():
		prompt.text = "[E]   Restore switching grid"
	elif power.available() and $Grid.enabled:
		prompt.text = "Restore the switching grid first."

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if $Grid.available():
			_begin(false)
			return
		if power.available():
			if not $Grid.enabled:
				_begin(true)
			return
	super._unhandled_input(event)

func _begin(phase: bool) -> void:
	get_viewport().set_input_as_handled()
	adjusting = phase
	viewing = true
	cursor = 0
	get_tree().paused = true
	$Coupling.show()
	display.queue_redraw()

func _close() -> void:
	viewing = false
	$Coupling.hide()
	get_tree().paused = false
	refresh()
	if rings == TARGET and power.enabled:
		power.interact()
	changed.emit()

static func dial(value: int, index: int) -> int:
	return (value >> (index*2)) & 3

func _turn(index: int) -> void:
	var shift := index*2
	var next := (dial(rings,index)+1)%4
	rings = (rings & ~(3 << shift)) | (next << shift)

func _flip() -> void:
	var x := cursor%3
	var y := cursor/3
	for i in 9:
		if absi(i%3-x)+absi(i/3-y) <= 1:
			cells ^= 1 << i

func handle_panel(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var code: int = event.physical_keycode if event.physical_keycode else event.keycode
	match code:
		KEY_ESCAPE:
			_close()
			return
		KEY_LEFT,KEY_RIGHT:
			cursor += -1 if code == KEY_LEFT else 1
		KEY_UP,KEY_DOWN:
			if not adjusting:
				cursor += -3 if code == KEY_UP else 3
		KEY_F:
			if adjusting:
				rings = 0
			else:
				cells = START
		KEY_E:
			if adjusting:
				_turn(cursor)
				if cursor < 2:
					_turn(cursor+1)
			else:
				_flip()
			if (adjusting and rings == TARGET) or (not adjusting and cells == FULL):
				_close()
				return
	cursor = posmod(cursor,3 if adjusting else 9)
	display.queue_redraw()
