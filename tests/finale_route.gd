extends "res://tests/gallery.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/finale.tscn")
	await scene_changed
	current_scene.get_node("Player/Pivot").set_process_unhandled_input(false)
	await ticks(20)
	var hero := current_scene.get_node("Player")
	var aegis := current_scene.get_node("Aegis")
	await frame("finale")
	await move_for("forward",20)
	await move_for("left",20)
	key(KEY_E)
	await move_for("right",20)
	await move_for("forward",60)
	await frame("aegis")
	var offset: Vector3 = aegis.get_node("Heart").global_position - hero.position
	offset.y = 0
	hero.pivot.rotation.y = atan2(-offset.x,-offset.z) + asin(0.52/offset.length())
	hero.pivot.get_node("Arm").rotation.x = 0.1
	Input.action_press("aim")
	await ticks(18)
	for stage in [960,480,0]:
		Input.action_press("fire")
		await ticks(84)
		Input.action_release("fire")
		print("boss ",aegis.health," player ",hero.health," at ",hero.position)
		check(aegis.health == stage,"rifle burst into exposed core")
		if stage > 0:
			key(KEY_F)
			await ticks(195)
			await frame("strike%d" % stage)
	Input.action_release("aim")
	hero.pivot.rotation.y = 0
	hero.pivot.get_node("Arm").rotation.x = 0
	await ticks(25)
	await move_for("forward",137)
	await move_for("left",30)
	key(KEY_E)
	await move_for("right",30)
	key(KEY_E)
	await ticks(10)
	check(paused and current_scene.decision != null,"choice unlocked")
	await frame("choice8")
	current_scene.find_child("Shut Down ECHO",true,false).pressed.emit()
	current_scene.find_child("Confirm",true,false).pressed.emit()
	await ticks(10)
	check(current_scene.finished and current_scene.find_child("Main Menu",true,false) != null,"preview epilogue")
	await finish_suite()
