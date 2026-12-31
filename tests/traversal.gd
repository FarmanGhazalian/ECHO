extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print(label, " ", ok)
	failed = failed or not ok

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event)

func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	var player: CharacterBody3D = current_scene.get_node("Player")
	await ticks(10)
	key(KEY_E)
	await ticks(3)
	check(current_scene.get_node("Access/Power").enabled and current_scene.get_node("Access/Display/Prompt").text.is_empty(), "out of range")
	check(player.is_on_floor(), "floor")
	Input.action_press("forward")
	await ticks(45)
	check(is_equal_approx(player.velocity.length(), 3.2), "walk")
	key(KEY_ESCAPE)
	var start := player.position
	await ticks(10)
	check(paused and player.position == start, "pause")
	key(KEY_ESCAPE)
	Input.action_press("sprint")
	await ticks(60)
	check(player.position.z < 0 and player.velocity.length() > 5.9, "sprint through doorway")
	await ticks(120)
	check(player.position.z < -8 and player.position.z > -8.6, "locked door")
	Input.action_release("forward")
	Input.action_release("sprint")
	var pivot: Node3D = player.get_node("Pivot")
	if DisplayServer.get_name() != "headless":
		var motion := InputEventMouseMotion.new()
		motion.screen_relative = Vector2(100, 60)
		root.push_input(motion)
		check(pivot.rotation.y < -0.2 and pivot.get_node("Arm").rotation.x < -0.3, "mouse look")
	pivot.rotation.y = PI
	await ticks(8)
	check(player.get_node("Pivot/Arm").get_hit_length() < 0.6, "camera retracts")
	var access := current_scene.get_node("Access")
	var prompt: Label = access.get_node("Display/Prompt")
	key(KEY_E)
	await ticks(4)
	check(prompt.text.contains("Locked") and access.get_node("Power").enabled, "locked feedback")
	Input.action_press("right")
	await ticks(56)
	Input.action_release("right")
	await ticks(12)
	await ticks(6)
	check(prompt.text.contains("Restore"), "power prompt")
	key(KEY_E)
	await ticks(3)
	check(prompt.text.is_empty() and access.get_node("Reader").enabled, "power restored")
	Input.action_press("left")
	await ticks(56)
	Input.action_release("left")
	await ticks(12)
	await ticks(6)
	check(prompt.text.contains("Open"), "reader prompt")
	key(KEY_E)
	await ticks(3)
	await ticks(60)
	Input.action_press("back")
	await ticks(90)
	Input.action_release("back")
	check(player.position.z < -11 and player.position.z > -11.6, "far wall")
	check(access.get_node("Display/Objective").text.contains("COMPLETE"), "mission complete")
	key(KEY_R)
	await ticks(8)
	check(current_scene.get_node("Player").position.z == 6, "restart")
	await finish_suite()

func finish_suite() -> void:
	# Give the audio mixer time to release playing streams after the scene exits.
	unload_current_scene()
	await process_frame
	if DisplayServer.get_name() == "headless":
		OS.delay_msec(180)
	quit(int(failed))
