extends "res://scripts/mission/access.gd"

signal changed
const ORDER := [1,2,0]
# Station IDs run west to east. The image rows are ring, flight, glass.
const ATLAS_ROWS := [1,0,2]
const NAMES := ["FLIGHT","RING","GLASS"]
const TIMES := ["05:30","04:10","04:42"]
const LINES := [
	"RESPONDER    /    I remember the rotors. Why was there no wind?",
	"VARGA    /    Leave the ring here. Metal distorts the scan.",
	"RESPONDER    /    Elena? I can see my body through the glass."
]
var step := 0
var viewing := false
var verifying := false
var selected := 0
@onready var points := [$Flight,$Ring,$Glass]
@onready var overlay := $Recall
@onready var image := $Recall/Image

func _ready() -> void:
	super._ready()
	overlay.hide()
	power.position = Vector3(-3,1,-2)
	$Panel.position = Vector3(-3,1,-3.1)
	$Power/Sign.font_size = 36
	for point in points:
		point.get_node("Sign").font_size = 32
	refresh()

func refresh() -> void:
	for i in 3:
		var bound := ORDER.find(i) < step
		points[i].get_node("Sign").text = TIMES[i]+"   /   "+("BOUND" if bound else NAMES[i])
		points[i].get_node("Sign").modulate = Color("78ffd2") if bound else Color.WHITE
	if power.enabled:
		objective.text = "Verify the false memory at the left console." if step == 3 else "Bind memories in time order.   %d / 3" % step

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if power.available() and step < 3:
		prompt.text = "Bind all three projections first."
	for point in points:
		if point.available():
			prompt.text = "[E]   View memory"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		for i in 3:
			if points[i].available():
				_begin(i,false)
				return
		if power.available():
			if step == 3:
				_begin(1,true)
			return
	super._unhandled_input(event)

func _begin(i: int, verify: bool) -> void:
	get_viewport().set_input_as_handled()
	selected = i
	verifying = verify
	viewing = true
	get_tree().paused = true
	overlay.show()
	_render()

func _close() -> void:
	viewing = false
	overlay.hide()
	get_tree().paused = false
	refresh()

static func still(index: int) -> AtlasTexture:
	var frame := AtlasTexture.new()
	frame.atlas = preload("res://assets/textures/recall.png")
	var h := floorf(frame.atlas.get_height()/3.0)
	frame.region = Rect2(0,h*ATLAS_ROWS[index]+4,frame.atlas.get_width(),h-8)
	return frame

func _render() -> void:
	image.texture = still(selected)
	image.modulate = Color(0.36,0.57,0.72)
	create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(image,"modulate",Color.WHITE,0.48)
	$Recall/Title.text = "NEURAL PLAYBACK     /     "+TIMES[selected]+"     •     "+NAMES[selected]
	$Recall/Line.text = LINES[selected]
	$Recall/Keys.text = "[E]   Bind next memory          [Esc]   Leave"
	$Recall/Clue.text = "Restore the sequence from earliest to latest."
	if verifying:
		$Recall/Clue.text = "Dispatch grounded all aircraft until 06:00. Which event was planted?"
		$Recall/Keys.text = "[←]   [→]   Browse          [E]   Reject memory          [Esc]   Leave"
	elif ORDER.find(selected) < step:
		$Recall/Keys.text = "[E]   Return to archive"

func handle_memory(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game"):
		_close()
	elif verifying and event is InputEventKey and event.pressed \
			and not event.echo and not event.is_action_pressed("interact"):
		var key: int = event.physical_keycode if event.physical_keycode else event.keycode
		if key not in [KEY_LEFT,KEY_RIGHT]:
			return
		selected = posmod(selected + (1 if key == KEY_RIGHT else -1),3)
		_render()
	elif event.is_action_pressed("interact"):
		if verifying:
			if selected != 0:
				$Recall/Clue.text = "That event matches the scan. Check the departure time."
				return
			_close()
			power.interact()
		elif ORDER.find(selected) > step:
			$Recall/Clue.text = "Earlier fragment missing. Find the projection marked "+TIMES[ORDER[step]]+"."
			return
		else:
			if ORDER.find(selected) == step:
				step += 1
			_close()
		changed.emit()
