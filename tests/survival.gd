extends "res://tests/gallery_campaign.gd"

func run() -> void:
	Save.path = "user://survival_test_%s.json" % DisplayServer.get_name()
	var story := Save.Finale.start({})
	story.merge({"awake":true,"aegis":0,"power":true,"ending":3,"unlocked":7,"complete":true},true)
	check(Save.save(story),"seed story")
	var original := FileAccess.get_file_as_bytes(Save.path)
	await menu()
	press_button("Survival Mode")
	await scene_changed
	await ticks(12)
	var director := current_scene.get_node("Access")
	var hero := current_scene.get_node("Player")
	var gear := current_scene.get_node("Loadout")
	check(gear.selected == 1 and gear.equipped,"rifle ready")
	await frame("survival")
	await ticks(245)
	check(director.wave == 1 and director.enemies.size() == 1,"opening wave")
	key(KEY_ESCAPE)
	var frozen: float = director.elapsed
	await ticks(60)
	check(paused and director.elapsed == frozen,"pause clock")
	key(KEY_ESCAPE)
	await ticks(100)
	await frame("survival_wave")
	gear.model.rounds = 0
	await visit(-4.5,7)
	check(gear.model.rounds == 18 and not current_scene.get_node("Supply").enabled,"supply")
	hero.health = 65
	for i in range(1,13):
		check(director.wave == i,"wave %d" % i)
		if i%3 == 0:
			var boss = director.boss
			check(boss.name == ("Choir" if i%6 == 3 else "Aegis"),"alternating boss")
			if i == 3:
				await frame("survival_boss")
			for phase in (2 if i%6 == 3 else 3):
				boss.take_damage(480)
				if boss.health > 0:
					check(boss.guard_health() > 0,"guard")
					boss.minion.take_damage(200)
					boss.remaining = 0
					await ticks(3)
		else:
			if i == 4:
				for j in 3:
					director.delay = 0
					await ticks(2)
				check(director.enemies.size() == 3 and director.pending == 1,"fourth waits at cap")
				director.enemies[0].take_damage(1000)
				await ticks(2)
				check(director.enemies.size() == 3 and director.pending == 0,"replacement fills vacancy")
			while director.pending > 0 or not director.enemies.is_empty():
				check(director.enemies.size() <= 3,"spawn cap")
				for unit in director.enemies.duplicate():
					unit.take_damage(1000)
				director.delay = 0
				await ticks(2)
		check(director.victories == i and director.countdown > 0,"wave clear")
		if i == 1:
			check(hero.health == 90 and director.score() >= 450,"health and score")
		await ticks(130)
		director.countdown = 0.01
		await ticks(4)
	check(director.wave == 13,"endless progression")
	hero.take_damage(100)
	await ticks(8)
	check(paused and current_scene.lost,"defeat")
	await frame("survival_loss")
	current_scene.get_node("HUD/Actions/Retry").pressed.emit()
	await scene_changed
	await ticks(12)
	check(not paused and current_scene.waves.score() == 0 and current_scene.player.health == 100,"fresh run")
	key(KEY_ESCAPE)
	current_scene.get_node("HUD/Actions/Home").pressed.emit()
	await scene_changed
	await ticks(12)
	check(current_scene.name == "Menu" and FileAccess.get_file_as_bytes(Save.path) == original,"campaign unchanged")
	press_button("Continue")
	check(Save.checkpoint.ending == 3,"story still accessible")
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(Save.path + ext)
	await finish_suite()
