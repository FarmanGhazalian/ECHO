extends "res://scripts/mission/mission.gd"

const Campaign = preload("res://scripts/save/campaign.gd")
var finished := false
var toast_time := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	super._ready()
	$Player.defeated.connect(_defeat)
	$HUD/Actions/Resume.pressed.connect(_set_paused.bind(false))
	$HUD/Actions/Retry.pressed.connect(_retry)
	$HUD/Actions/Save.pressed.connect(_checkpoint)
	$HUD/Actions/Home.pressed.connect(_home)
	if Campaign.active:
		Campaign.restore(self,Campaign.checkpoint)
		$EntryCheckpoint.reached.connect(_checkpoint)
		$SectorCheckpoint.reached.connect(_checkpoint)
		if has_node("Sentinel"):
			$Sentinel.destroyed.connect($SectorCheckpoint.activate)
		$Access.completed.connect(_complete)
	_set_paused(false)

func _unhandled_input(event: InputEvent) -> void:
	if finished:
		return
	if $Archive.journal.visible:
		if event.is_action_pressed("journal") or event.is_action_pressed("pause_game"):
			$Archive.set_open(false)
		elif event.is_action_pressed("ui_left") or _arrow(event, KEY_LEFT):
			$Archive.show_page(-1)
		elif event.is_action_pressed("ui_right") or _arrow(event, KEY_RIGHT):
			$Archive.show_page(1)
		return
	if event.is_action_pressed("journal") and not get_tree().paused:
		$Archive.set_open(true)
	elif event.is_action_pressed("pause_game") and $Player.health > 0:
		_set_paused(not get_tree().paused)
	elif event.is_action_pressed("restart"):
		_retry()

func _set_paused(value: bool) -> void:
	get_tree().paused = value
	$HUD/Pause.visible = value
	$HUD/Shade.visible = value
	$Access/Display.visible = not value
	$Loadout/HUD.visible = not value
	$HUD/Instruments.visible = not value
	$HUD/Actions.visible = value
	$HUD/Actions/Resume.visible = $Player.health > 0
	$HUD/Actions/Save.visible = $Player.health > 0 and Campaign.active
	if value:
		var focus := $HUD/Actions/Resume if $Player.health > 0 else $HUD/Actions/Retry
		focus.grab_focus()
	$Archive/Display.visible = not value
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED
	$HUD/Controls.visible = value

func _defeat() -> void:
	_set_paused(true)
	$HUD/Controls.hide()
	$HUD/Pause.text = "SIGNAL LOST"

func _arrow(event: InputEvent, code: Key) -> bool:
	return event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == code

func _checkpoint() -> void:
	if finished or $Player.health <= 0:
		return
	var saved := Campaign.save(Campaign.capture(self))
	$HUD/Save.text = "Checkpoint saved" if saved else "Save failed. Retry available this session."
	toast_time = 2.4

func _process(delta: float) -> void:
	if toast_time > 0:
		toast_time -= delta
		if toast_time <= 0:
			$HUD/Save.text = ""

func _complete() -> void:
	finished = true
	var saved := Campaign.save(Campaign.capture(self,true))
	call_deferred("_summary",saved)

func _retry() -> void:
	_set_paused(false)
	get_tree().reload_current_scene()

func _home() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(Campaign.MENU)

func _summary(saved: bool) -> void:
	get_tree().paused = true
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var menu := preload("res://scenes/main/menu.tscn").instantiate()
	menu.summary = true
	menu.failure = "Progress saved" if saved else "Could not save chapter."
	layer.add_child(menu)
