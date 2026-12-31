extends "res://tests/traversal.gd"

func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	var gun := current_scene.get_node("Loadout")
	await ticks(8)
	key(KEY_E)
	await ticks(4)
	check(not gun.equipped, "out of reach")
	Input.action_press("forward")
	await ticks(60)
	Input.action_release("forward")
	await ticks(12)
	check(gun.status.text.contains("Equip"), "prompt")
	key(KEY_E)
	await ticks(4)
	check(gun.equipped and not gun.pickup.visible and gun.suit.has_node("Model"), "equipped")
	key(KEY_E)
	await ticks(4)
	check(not gun.pickup.enabled, "single use")
	var player := current_scene.get_node("Player")
	player.position = Vector3(2.48,0,3)
	gun.pivot.get_node("Arm").rotation.x = 0
	Input.action_press("aim")
	await ticks(8)
	key(KEY_E)
	check(gun.model.reserve == 16, "ammo")
	shoot()
	await ticks(2)
	shoot()
	await ticks(2)
	check(gun.model.rounds == 7 and gun.get_node("Target").health == 75, "hit and cooldown")
	key(KEY_F)
	await ticks(20)
	shoot()
	await ticks(3)
	check(gun.model.rounds == 7, "reload blocks shot")
	await ticks(60)
	check(gun.model.rounds == 8 and gun.model.reserve == 15, "reload transfer")
	player.health = 0
	shoot()
	await ticks(3)
	check(gun.model.rounds == 8, "dead")
	player.health = 100
	for i in 9:
		shoot()
		await ticks(18)
	check(gun.model.rounds == 0 and gun.get_node("Target").health == 0, "empty and target cleared")
	Input.action_release("aim")
	# Fixed FPS simulation can outrun the audio thread during headless tests.
	if DisplayServer.get_name() == "headless":
		OS.delay_msec(220)
	key(KEY_R)
	await ticks(10)
	check(not current_scene.get_node("Loadout").equipped, "reset")
	await finish_suite()

func shoot() -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event)
