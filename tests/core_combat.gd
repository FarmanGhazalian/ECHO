extends "res://tests/signal_combat.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/core.tscn")
	await scene_changed
	await ticks(10)
	var player := current_scene.get_node("Player")
	var drone := current_scene.get_node("Bastion")
	var guard := current_scene.get_node("Prism")
	await visit(player,Vector3(-2,0,12))
	player.pivot.get_node("Arm").rotation.x = 0
	drone.take_damage(20)
	check(drone.health == 140,"armour")
	player.position = Vector3(-4,0,5)
	await ticks(155)
	check(player.health == 68,"heavy pulse")
	await kill(player,drone,8)
	key(KEY_F)
	await ticks(105)
	player.position = Vector3(4,0,0)
	await ticks(145)
	check(player.health == 44 and guard.repeat_delay > 0,"first beam")
	await ticks(45)
	check(player.health == 20,"second beam")
	await kill(player,guard,11)
	await ticks(110)
	await finish_suite()
