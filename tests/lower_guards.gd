extends "res://tests/gallery.gd"

func run() -> void:
	for first in [true,false]:
		change_scene_to_file("res://scenes/main/lower.tscn")
		await scene_changed
		var hero := current_scene.get_node("Player")
		hero.pivot.set_process_unhandled_input(false)
		var boss := current_scene.get_node("Choir")
		# Isolate each guard's attack and hitbox from the boss attacks.
		boss.set_physics_process(false)
		boss.restore(960 if first else 480,true,75 if first else 100)
		var guard = boss.minion
		hero.position = guard.position + Vector3(-0.52,0.05,3 if first else 7)
		await ticks(150)
		check(hero.health == (85 if first else 82),guard.designation + " attack")
		Input.action_press("aim")
		await ticks(10)
		for i in (3 if first else 4):
			shoot()
			await ticks(17)
		Input.action_release("aim")
		check(boss.guard_health() == 0,guard.designation + " killed by K9")
	await finish_suite()
