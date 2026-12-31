extends "res://tests/responder.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/gallery.tscn")
	await scene_changed
	await ticks(10)
	var player := current_scene.get_node("Player")
	var access := current_scene.get_node("Access")
	player.position = Vector3(-2.7,0,3.4)
	await ticks(6)
	key(KEY_E)
	check(access.power.enabled and access.prompt.text.contains("Missing"),"empty socket rejected")
	player.position = Vector3(0,0,10)
	player.pivot.get_node("Arm").rotation.x = 0
	await engage(player,current_scene.get_node("Scout"),3)
	check(not current_scene.get_node("Sentinel").exposed,"second room isolated")
	player.position = Vector3(-4,0,10)
	await ticks(5)
	key(KEY_E)
	player.position = Vector3(-2.7,0,3.4)
	await ticks(6)
	key(KEY_E)
	await ticks(68)
	player.position = Vector3(0,0,-1)
	await engage(player,current_scene.get_node("Sentinel"),5)
	player.position = Vector3(4,0,-4)
	await ticks(6)
	key(KEY_E)
	await ticks(4)
	check(access.error_time > 0 and access.step == 0 and not access.reader.enabled,"incorrect relay resets")
	await ticks(108)
	await finish_suite()

func engage(player: Node, enemy: Node, shots: int) -> void:
	var hp: int = player.health
	await ticks(160)
	check(enemy.exposed and player.health < hp, enemy.designation + " attacks")
	Input.action_press("aim")
	await frame(enemy.designation)
	for i in shots:
		var offset: Vector3 = enemy.position - player.position
		player.pivot.rotation.y = atan2(-offset.x,-offset.z) + asin(0.52 / offset.length())
		await ticks(5)
		shoot()
		await ticks(14)
	Input.action_release("aim")
	check(enemy.health == 0,enemy.designation + " destroyed by K9")
	player.pivot.rotation.y = 0
