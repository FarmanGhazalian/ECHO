extends "res://tests/gallery.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/lower.tscn")
	await scene_changed
	current_scene.get_node("Player/Pivot").set_process_unhandled_input(false)
	await ticks(20)
	var hero := current_scene.get_node("Player")
	var choir := current_scene.get_node("Choir")
	await frame("lower")
	await move_for("forward",20)
	await move_for("left",20)
	key(KEY_E)
	await move_for("right",20)
	await move_for("forward",60)
	await frame("choir")
	var offset: Vector3 = choir.get_node("Heart").global_position - hero.position
	offset.y = 0
	hero.pivot.rotation.y = atan2(-offset.x,-offset.z) + asin(0.52/offset.length())
	hero.pivot.get_node("Arm").rotation.x = 0.1
	Input.action_press("aim")
	await ticks(18)
	for stage in [480,0]:
		Input.action_press("fire")
		await ticks(84)
		Input.action_release("fire")
		print("boss ",choir.health," player ",hero.health," at ",hero.position)
		check(choir.health == stage,"rifle burst into exposed core")
		if stage == 480:
			key(KEY_F)
			await ticks(195)
			await frame("strike")
	Input.action_release("aim")
	hero.pivot.rotation.y = 0
	hero.pivot.get_node("Arm").rotation.x = 0
	await ticks(25)
	await move_for("forward",137)
	await move_for("left",30)
	key(KEY_E)
	await move_for("right",30)
	key(KEY_E)
	await ticks(65)
	check(current_scene.get_node("Access/Exit").unlocked,"memory lift")
	await move_for("forward",57)
	check(current_scene != null and current_scene.name == "Menu","walked to exit")
	await finish_suite()
