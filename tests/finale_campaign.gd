extends "res://tests/gallery_campaign.gd"

const Endings = preload("res://scripts/ui/endings.gd")

func run() -> void:
	Save.path = "user://finale_campaign_%s.json" % DisplayServer.get_name()
	if OS.get_cmdline_user_args().has("resume"):
		await resume_finale()
	else:
		await begin_finale()
	await finish_suite()

func begin_finale() -> void:
	var last := Save.Core.start({})
	last.merge({"arrival_log":true,"gallery_log":true,"ward_log":true,"signal_log":true,
		"lower_log":true,"memory_log":true,"log":true,"owned1":true,"cells":511,"rings":6,
		"power":true,"door":true,"complete":true},true)
	check(Save.save(last),"completed core")
	await menu()
	press_button("Continue")
	press_button("Chapter 08   •   ECHO")
	await scene_changed
	await ticks(12)
	var archive := current_scene.get_node("Archive")
	check(archive.entries.size() == 14 and archive.voice.stream.resource_path.ends_with("kept.wav"),"Varga and history")
	await visit(2,12)
	check(Save.load_slot().owned1 and Save.load_slot().owned2,"equipment")
	await visit(5,10.5)
	check(paused and archive.page.get_node("Title").text == "The worn edge","letter")
	key(KEY_LEFT)
	check(archive.page.get_node("Title").text == "07   /   The census","previous entry")
	key(KEY_J)
	await visit(0,8)
	var boss := current_scene.get_node("Aegis")
	boss.take_damage(1500)
	boss.take_damage(1500)
	check(Save.load_slot().aegis == 960 and boss.guard_health() == 75,"phase shield")
	current_scene.get_node("Player").take_damage(100)
	key(KEY_R)
	await scene_changed
	await ticks(12)
	boss = current_scene.get_node("Aegis")
	check(boss.health == 960 and boss.minion.designation == "RIPPER","retry")
	boss.take_damage(500)
	check(Save.load_slot().aegis == 480 and Save.load_slot().guard == 100,"phase three")
	var invalid := Save.load_slot()
	invalid.power = true
	check(Save.Finale.validate(invalid).is_empty(),"no early decision")

func resume_finale() -> void:
	await menu()
	press_button("Continue")
	await scene_changed
	await ticks(12)
	var boss := current_scene.get_node("Aegis")
	check(boss.health == 480 and boss.minion.designation == "SPITTER","final phase restored")
	boss.take_damage(480)
	await visit(-3,-7.7)
	var archive := current_scene.get_node("Archive")
	if archive.pending:
		archive.voice.finished.emit()
	check(archive.entries.size() == 16 and archive.voice.stream.resource_path.ends_with("vow.wav"),"ECHO and all records")
	await visit(0,-7.7)
	press_button("Destroy ECHO")
	press_button("Return")
	await ticks(6)
	check(not paused and not Save.load_slot().complete,"cancelled preview")
	for i in 3:
		key(KEY_E)
		await ticks(5)
		check(paused and current_scene.decision != null,"decision")
		press_button(Endings.TITLES[i])
		check(not Save.load_slot().complete,"preview before commit")
		press_button("Confirm")
		await ticks(45)
		var data := Save.load_slot()
		check(data.complete and data.ending == i+1 and data.unlocked == (1 << (i+1))-1,"ending stored")
		await frame("ending%d" % (i+1))
		press_button("Main Menu")
		await scene_changed
		await ticks(10)
		press_button("Continue")
		check(Save.checkpoint.ending == i+1,"completed Continue")
		if i < 2:
			press_button("Revisit decision")
			await scene_changed
			await ticks(15)
			check(current_scene.get_node("Aegis").health == 0,"return to interface")
	var invalid := Save.load_slot()
	invalid.unlocked = 1
	check(Save.Finale.validate(invalid).is_empty(),"invalid outcome")
	press_button("Replay Chapter 08")
	await scene_changed
	await ticks(10)
	var replay := Save.load_slot()
	check(replay.aegis == 1440 and not replay.complete and replay.unlocked == 7 and replay.owned1 and not replay.owned2,"replay keeps endings")
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(Save.path + ext)
