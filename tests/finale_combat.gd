extends "res://tests/gallery_campaign.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/finale.tscn")
	await scene_changed
	await ticks(10)
	var hero := current_scene.get_node("Player")
	var boss := current_scene.get_node("Aegis")
	var gun = current_scene.get_node("Loadout").guns[0]
	boss.take_damage(1440)
	check(boss.health == 1440,"dormant")
	await visit(-3,-7.7)
	check(current_scene.get_node("Access/Power").enabled,"sealed interface")
	gun.rounds = 1
	gun.reserve = 0
	hero.pivot.rotation.y = PI/2
	Input.action_press("aim")
	await ticks(8)
	shoot()
	await ticks(4)
	Input.action_release("aim")
	hero.pivot.rotation.y = 0
	check(gun.rounds == 0 and boss.health == 1440,"missed last round")
	await visit(-4.5,7)
	check(gun.rounds == 8 and gun.reserve > 0,"resupply")
	boss.take_damage(480)
	boss.minion.take_damage(75)
	await ticks(195)
	check(boss.circle and boss.in_danger(),"second phase disc")
	hero.position.x += 3
	await ticks(90)
	check(hero.health == 100,"disc evaded")
	boss.take_damage(480)
	boss.minion.take_damage(100)
	await ticks(195)
	check(boss.crossing and boss.get_node("Cross").visible,"crossing attack")
	hero.position.x += 2
	check(boss.in_danger(),"second lane")
	hero.position.z -= 2
	check(not boss.in_danger(),"diagonal exit")
	hero.position.x -= 2
	await ticks(72)
	check(hero.health == 70,"cross hits once")
	boss.take_damage(480)
	check(boss.collision_layer == 0 and not boss.get_node("Cross").visible,"clear")
	await finish_suite()
