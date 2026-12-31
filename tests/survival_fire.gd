extends "res://tests/signal_combat.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/survival.tscn")
	await scene_changed
	var hero := current_scene.get_node("Player")
	var waves := current_scene.get_node("Access")
	hero.pivot.set_process_unhandled_input(false)
	hero.pivot.get_node("Arm").rotation.x = 0
	await ticks(255)
	await kill(hero,waves.enemies[0],6)
	await ticks(112)
	await kill(hero,waves.enemies[0],6)
	check(waves.victories == 1 and waves.kills == 2,"wave one with rifle")
	await ticks(444)
	check(waves.wave == 2 and not waves.enemies.is_empty(),"automatic next wave")
	await ticks(200)
	await frame("survival_live")
	await ticks(1100)
	check(paused and hero.health == 0,"hostile attacks end run")
	key(KEY_R)
	await scene_changed
	await ticks(12)
	check(current_scene.waves.wave == 0 and not paused,"keyboard restart")
	await finish_suite()
