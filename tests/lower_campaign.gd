extends "res://tests/gallery_campaign.gd"

func run() -> void:
	Save.path = "user://lower_campaign_%s.json" % DisplayServer.get_name()
	if OS.get_cmdline_user_args().has("resume"):
		await resume_lower()
	else:
		await enter_lower()
	await finish_suite()

func enter_lower() -> void:
	var previous := Save.Transmission.start({})
	previous.merge({"arrival_log":true,"gallery_log":true,"ward_log":true,"log":true,
		"owned1":true,"power":true,"bearing":135,"pulses":5,"door":true,"complete":true},true)
	check(Save.save(previous),"completed rooftop")
	await menu()
	press_button("Continue")
	press_button("Chapter 05   •   The Lower Sector")
	await scene_changed
	await ticks(12)
	var archive := current_scene.get_node("Archive")
	check(archive.entries.size() == 8 and archive.voice.stream.resource_path.ends_with("deep.wav"),"history and Varga")
	await visit(2,12)
	check(Save.load_slot().owned1 and Save.load_slot().owned2,"retain rifle and acquire shotgun")
	await visit(5,10.5)
	check(paused and archive.page.get_node("Title").text == "The roll call","vault transcript")
	key(KEY_LEFT)
	check(archive.page.get_node("Title").text == "04   /   Return address","dispatch history")
	key(KEY_J)
	await visit(0,8)
	var boss := current_scene.get_node("Choir")
	check(Save.load_slot().guard == 75,"threshold checkpoint")
	boss.take_damage(480)
	check(Save.load_slot().choir == 480,"phase checkpoint")
	current_scene.get_node("Player").take_damage(100)
	key(KEY_R)
	await scene_changed
	await ticks(12)
	boss = current_scene.get_node("Choir")
	check(boss.health == 480 and boss.minion.designation == "SPITTER","retry phase two")
	boss.minion.take_damage(25)
	key(KEY_ESCAPE)
	press_button("Save")
	press_button("Resume")
	var invalid := Save.load_slot()
	invalid.power = true
	check(Save.Lower.validate(invalid).is_empty(),"reject premature extraction")

func resume_lower() -> void:
	await menu()
	press_button("Continue")
	await scene_changed
	await ticks(12)
	var boss := current_scene.get_node("Choir")
	var archive := current_scene.get_node("Archive")
	check(boss.health == 480 and boss.guard_health() == 75 and archive.entries.size() == 9,"restore combat and journal")
	boss.take_damage(480)
	check(Save.load_slot().guard == 0 and Save.load_slot().choir == 0,"victory checkpoint")
	await visit(-3,-7.7)
	if archive.pending:
		archive.voice.finished.emit()
	check(archive.entries.size() == 10 and archive.voice.stream.resource_path.ends_with("choir.wav"),"final memory and ECHO")
	await visit(0,-7.7)
	key(KEY_R)
	await scene_changed
	await ticks(12)
	check(current_scene.get_node("Access/Exit").unlocked and current_scene.get_node("Choir").health == 0,"lift restored")
	await visit(0,-10.5)
	await ticks(40)
	check(paused and Save.load_slot().complete,"chapter five complete")
	await frame("lower_complete")
	press_button("Main Menu")
	await scene_changed
	await ticks(7)
	press_button("Continue")
	press_button("Replay Chapter 05")
	await scene_changed
	await ticks(12)
	var data := Save.load_slot()
	check(data.owned1 and not data.owned2 and not data.awake and not data.complete,"replay entry loadout")
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(Save.path + ext)
