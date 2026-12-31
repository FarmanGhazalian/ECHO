extends "res://tests/gallery_campaign.gd"

func run() -> void:
	Save.path = "user://memory_campaign_%s.json" % DisplayServer.get_name()
	if OS.get_cmdline_user_args().has("resume"):
		await resume_memory()
	else:
		await enter_memory()
	await finish_suite()

func enter_memory() -> void:
	var last := Save.Lower.start({})
	last.merge({"arrival_log":true,"gallery_log":true,"ward_log":true,"signal_log":true,"log":true,
		"owned2":true,"power":true,"awake":true,"choir":0,"door":true,"complete":true},true)
	check(Save.save(last),"completed vault")
	await menu()
	press_button("Continue")
	press_button("Chapter 06   •   Lost Memories")
	await scene_changed
	await ticks(12)
	var archive := current_scene.get_node("Archive")
	var recall := current_scene.get_node("Access")
	check(archive.entries.size() == 10 and archive.voice.stream.resource_path.ends_with("ring.wav"),"history and Varga")
	await visit(-2,12)
	check(Save.load_slot().owned1 and Save.load_slot().owned2,"loadout")
	await visit(5,10.5)
	check(paused and archive.page.get_node("Title").text == "Grounded","log")
	key(KEY_LEFT)
	check(archive.page.get_node("Title").text == "05   /   One voice","earlier record")
	key(KEY_J)
	await visit(-3,-2)
	check(not paused and recall.power.enabled,"verification locked")
	await visit(-4,6)
	var timer: float = current_scene.get_node("Flicker").clock
	await ticks(120)
	check(paused and current_scene.get_node("Flicker").clock == timer,"freeze combat")
	key(KEY_E)
	check(paused and recall.step == 0,"out of order")
	key(KEY_ESCAPE)
	await visit(0,6)
	key(KEY_E)
	check(Save.load_slot().step == 1,"first fragment")
	current_scene.get_node("Flicker").take_damage(60)
	current_scene.get_node("Player").take_damage(100)
	key(KEY_R)
	await scene_changed
	await ticks(10)
	check(current_scene.get_node("Access").step == 1 and not current_scene.has_node("Flicker"),"death retry")
	var invalid := Save.load_slot()
	invalid.power = true
	check(Save.Memory.validate(invalid).is_empty(),"invalid transfer rejected")

func resume_memory() -> void:
	await menu()
	press_button("Continue")
	await scene_changed
	await ticks(12)
	var archive := current_scene.get_node("Archive")
	check(archive.entries.size() == 11 and not current_scene.has_node("Flicker"),"journal and combat restored")
	await visit(0,6)
	key(KEY_E)
	check(Save.load_slot().step == 1,"no duplicate binding")
	await visit(4,6)
	key(KEY_E)
	await visit(-4,6)
	key(KEY_E)
	await visit(-3,-2)
	key(KEY_RIGHT)
	key(KEY_LEFT)
	key(KEY_LEFT)
	key(KEY_E)
	if archive.pending:
		archive.voice.finished.emit()
	check(archive.entries.size() == 12 and archive.voice.stream.resource_path.ends_with("transfer.wav"),"transfer and ECHO")
	check(Save.load_slot().power,"revelation saved")
	await visit(0,-7.7)
	key(KEY_R)
	await scene_changed
	await ticks(12)
	check(current_scene.get_node("Access/Exit").unlocked,"lift restored")
	await visit(0,-10.5)
	await ticks(44)
	check(paused and Save.load_slot().complete,"chapter six complete")
	await frame("memory_complete")
	press_button("Main Menu")
	await scene_changed
	await ticks(7)
	press_button("Continue")
	press_button("Replay Chapter 06")
	await scene_changed
	await ticks(12)
	var data := Save.load_slot()
	check(not data.owned1 and data.owned2 and data.step == 0 and not data.complete,"clean replay")
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(Save.path + ext)
