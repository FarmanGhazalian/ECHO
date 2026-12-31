extends "res://tests/gallery_campaign.gd"

func run() -> void:
	Save.path = "user://signal_campaign_%s.json" % DisplayServer.get_name()
	if OS.get_cmdline_user_args().has("resume"):
		await resume_roof()
	else:
		await start_roof()
	await finish_suite()

func start_roof() -> void:
	var previous := Save.Ward.start({"arrival_log":true,"log":true})
	previous.merge({"owned1":true,"log":true,"inlet":2,"outlet":1,"power":true,
		"isolated":true,"door":true,"complete":true},true)
	check(Save.save(previous),"legacy ward")
	await menu()
	press_button("Continue")
	press_button("Chapter 04   •   The Signal")
	await scene_changed
	await ticks(10)
	var archive := current_scene.get_node("Archive")
	var link := current_scene.get_node("Access")
	check(archive.entries.size() == 6 and archive.voice.stream.resource_path.ends_with("air.wav"),"history and Varga")
	await visit(2,12)
	check(Save.load_slot().owned1 and Save.load_slot().owned2,"inherited rifle and new shotgun")
	await visit(4,10.5)
	check(paused and archive.page.get_node("Title").text == "Line check","dispatch")
	key(KEY_J)
	current_scene.get_node("Pulse").take_damage(100)
	current_scene.get_node("Lance").take_damage(25)
	await visit(-3,8)
	key(KEY_E)
	check(Save.load_slot().bearing == 90,"partial bearing")
	key(KEY_E)
	await visit(3,4)
	check(Save.load_slot().power and archive.entries.size() == 8,"carrier and project report")
	if archive.pending:
		archive.voice.finished.emit()
	check(archive.voice.stream.resource_path.ends_with("reply4.wav"),"ECHO response")
	await ticks(64)
	await visit(-3,-4)
	key(KEY_LEFT)
	key(KEY_LEFT)
	check(Save.load_slot().pulses == 2 and paused,"partial response saved")
	key(KEY_ESCAPE)
	check(not paused and not link.decoding,"disconnect")
	key(KEY_ESCAPE)
	press_button("Save")
	press_button("Resume")
	current_scene.get_node("Player").take_damage(100)
	key(KEY_R)
	await scene_changed
	await ticks(10)
	check(current_scene.get_node("Access").reply == ".." and not current_scene.has_node("Pulse"),"retry")
	var invalid := Save.load_slot()
	invalid.door = true
	check(Save.Transmission.validate(invalid).is_empty(),"reject impossible lift")

func resume_roof() -> void:
	await menu()
	press_button("Continue")
	await scene_changed
	await ticks(12)
	var link := current_scene.get_node("Access")
	check(link.reply == ".." and not link.reader.enabled and link.bearing == 135,"restored partially decoded call")
	check(current_scene.get_node("Archive").entries.size() == 8 and current_scene.get_node("Lance").health == 125,"restored records and combat")
	await visit(-3,-4)
	for code in [KEY_RIGHT,KEY_RIGHT,KEY_LEFT]:
		key(code)
	check(link.reader.enabled and not paused and Save.load_slot().pulses == 5,"finish reply")
	await visit(0,-7.7)
	check(Save.load_slot().door,"send call")
	key(KEY_R)
	await scene_changed
	await ticks(12)
	check(current_scene.get_node("Access/Exit").unlocked,"lift restore")
	await visit(0,-10.5)
	await ticks(40)
	check(paused and Save.load_slot().complete,"chapter four complete")
	await frame("signal_complete")
	press_button("Main Menu")
	await scene_changed
	await ticks(7)
	press_button("Continue")
	press_button("Replay Chapter 04")
	await scene_changed
	await ticks(12)
	var data := Save.load_slot()
	check(data.owned1 and not data.owned2 and data.pulses == 0 and not data.complete,"replay entry loadout")
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(Save.path + ext)
