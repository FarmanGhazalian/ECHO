extends Node3D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$Player.defeated.connect(_defeat)
	_set_paused(false)

func _unhandled_input(event: InputEvent) -> void:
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
		_set_paused(false)
		get_tree().reload_current_scene()

func _set_paused(value: bool) -> void:
	get_tree().paused = value
	$HUD/Pause.visible = value
	$Archive/Display.visible = not value
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED
	$HUD/Controls.visible = value

func _defeat() -> void:
	_set_paused(true)
	$HUD/Controls.hide()
	$HUD/Pause.text = "SIGNAL LOST\nR   Restart"

func _arrow(event: InputEvent, code: Key) -> bool:
	return event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == code
