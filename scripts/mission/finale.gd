extends "res://scripts/session.gd"

const Endings = preload("res://scripts/ui/endings.gd")
var decision: CanvasLayer
var ending := 0

func _ready() -> void:
	super._ready()
	$Player/Pivot/Arm.rotation.x = 0.035
	$Access.decide.connect(_choose)
	if Campaign.active:
		$Loadout.collected.connect(_checkpoint)
		$Aegis.milestone.connect(_checkpoint)
		$Aegis.defeated.connect(_checkpoint)
	else:
		$Loadout/Pickup.enabled = false
		$Loadout/Pickup.used.emit()

func _unhandled_input(event: InputEvent) -> void:
	if decision:
		if event.is_action_pressed("pause_game"):
			_cancel()
		return
	super._unhandled_input(event)

func _choose() -> void:
	if decision or finished:
		return
	decision = Endings.new()
	decision.chosen.connect(_commit)
	decision.cancelled.connect(_cancel)
	add_child(decision)
	$Archive/Voice.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _cancel() -> void:
	decision.queue_free()
	decision = null
	$Archive/Voice.process_mode = Node.PROCESS_MODE_INHERIT
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _commit(index: int) -> void:
	if finished:
		return
	ending = index+1
	decision.queue_free()
	decision = null
	$Archive/Voice.stop()
	if Campaign.active:
		_complete()
	else:
		finished = true
		var layer := CanvasLayer.new()
		layer.layer = 10
		add_child(layer)
		var menu := preload("res://scenes/main/menu.tscn").instantiate()
		menu.summary = true
		menu.preview_ending = ending
		layer.add_child(menu)
