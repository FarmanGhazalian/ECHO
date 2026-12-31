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
	check(player.position.z < -11 and player.position.z > -11.6, "wall")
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
	key(KEY_R)
	await ticks(8)
	check(current_scene.get_node("Player").position.z == 6, "restart")
	quit(int(failed))
