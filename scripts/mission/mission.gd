extends Node3D

var respawn: Marker3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if has_node("EnemySpawn"):
		$EnemySpawn.spawn()
	$Access.completed.connect(_transition)
	if has_node("Checkpoint"):
		$Checkpoint.reached.connect(_mark_checkpoint)
		$Player.defeated.connect(_return_to_marker)

func _transition() -> void:
	var path: String = $Access.route.destination
	if not path.is_empty():
		get_tree().change_scene_to_file.call_deferred(path)

func _mark_checkpoint() -> void:
	respawn = $Checkpoint

func _return_to_marker() -> void:
	if respawn == null:
		get_tree().reload_current_scene.call_deferred()
		return
	respawn.place($Player)
	$Player.health = 100
	$Player.hurt = 0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		_return_to_marker()
	elif event.is_action_pressed("pause_game"):
		get_tree().change_scene_to_file("res://scenes/main/menu.tscn")
