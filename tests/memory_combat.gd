extends "res://tests/signal_combat.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/memory.tscn")
	await scene_changed
	await ticks(10)
	var player := current_scene.get_node("Player")
	var drone := current_scene.get_node("Flicker")
	var guard := current_scene.get_node("Custodian")
	await visit(player,Vector3(-2,0,12))
	player.pivot.get_node("Arm").rotation.x = 0
	player.position = Vector3(-4,0,4)
	await ticks(125)
	check(player.health == 88,"drone pulse")
	await kill(player,drone,5)
	player.position = Vector3(3,0,1)
	await ticks(50)
	guard.take_damage(20)
	check(guard.protected_now() and guard.health == 120,"tracking shield")
	await ticks(110)
	check(player.health == 66 and not guard.protected_now(),"locked strike")
	await kill(player,guard,8)
	await ticks(110)
	await finish_suite()
