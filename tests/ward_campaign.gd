extends "res://tests/gallery_campaign.gd"

func run() -> void:
	Save.path = "user://ward_campaign_%s.json" % DisplayServer.get_name()
	if OS.get_cmdline_user_args().has("resume"):
		await resume_ward()
	else:
		await start_ward()
	await finish_suite()

func start_ward() -> void:
	var old := Save.gallery_start(true)
	old.merge({"cell":true,"power":true,"step":3,"door":true,"log":true,"complete":true},true)
	check(Save.save(old),"completed gallery slot")
	await menu()
	press_button("Continue")
	press_button("Chapter 03   •   Containment")
	await scene_changed
	await ticks(10)
	var gear := current_scene.get_node("Loadout")
	var archive := current_scene.get_node("Archive")
	check(archive.entries.size() == 4 and archive.voice.stream.resource_path.ends_with("ward.wav"),"history and Varga")
	await visit(-2,12)
	await visit(2,12)
	await visit(4,14)
	check(gear.selected == 2 and gear.guns[0].reserve == 16,"K9 ammo preserves shotgun")
	await visit(4,8.6)
	check(paused and archive.entries.size() == 5 and archive.page.get_node("Title").text == "Borrowed voices","nurse evidence")
	key(KEY_J)
	key(KEY_2)
	Input.action_press("aim")
	shoot()
	await ticks(8)
	Input.action_release("aim")
	# Make combat state deterministic independently of the live attack test.
	current_scene.get_node("Stalker").take_damage(175)
	current_scene.get_node("Matron").take_damage(25)
	await visit(-3,5)
	key(KEY_ESCAPE)
	press_button("Save")
	press_button("Resume")
	var data := Save.load_slot()
	check(data.inlet == 1 and not data.power and data.owned1 and data.owned2,"partial pressure and racks")
	check(data.selected == 1 and data.rounds1 == 17 and gear.guns[2].rounds == 4,"independent magazines")
	var invalid := data.duplicate()
	invalid.rounds1 = 200
	check(Save.Ward.validate(invalid).is_empty(),"reject invalid ammo")
	invalid = data.duplicate()
	invalid.door = true
	check(Save.Ward.validate(invalid).is_empty(),"reject impossible gate")
	current_scene.get_node("Player").take_damage(100)
	check(paused,"defeat")
	key(KEY_R)
	await scene_changed
	await ticks(10)
	check(not current_scene.has_node("Stalker") and current_scene.get_node("Matron").health == 200,"retry creatures")

func resume_ward() -> void:
	await menu()
	press_button("Continue")
	await scene_changed
	await ticks(12)
	var gear := current_scene.get_node("Loadout")
	var archive := current_scene.get_node("Archive")
	check(gear.selected == 1 and gear.model.rounds == 17 and not gear.racks[1].enabled,"weapon restore")
	check(archive.entries.size() == 5 and not archive.terminal.enabled,"journal restore")
	await visit(-3,5)
	await visit(3,5)
	await visit(0,3.4)
	check(Save.load_slot().power and archive.entries.size() == 6,"pressure restore and audit")
	if archive.pending:
		archive.voice.finished.emit()
	check(archive.voice.stream.resource_path.ends_with("bed.wav"),"ECHO response")
	await ticks(64)
	await visit(4,-5)
	check(Save.load_slot().isolated and not Save.load_slot().door,"isolated before reader")
	key(KEY_R)
	await scene_changed
	await ticks(10)
	check(current_scene.get_node("Access").reader.enabled and not current_scene.get_node("Coolant").visible,"safe ward restored")
	await visit(0,-7.7)
	await ticks(65)
	await visit(0,-10.5)
	await ticks(30)
	check(paused and Save.load_slot().complete,"ward complete")
	await frame("ward_complete")
	press_button("Main Menu")
	await scene_changed
	await ticks(8)
	press_button("Continue")
	press_button("Replay Chapter 03")
	await scene_changed
	await ticks(10)
	check(Save.load_slot() == Save.Ward.start({"arrival_log":true,"log":true}),"clean replay")
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(Save.path + ext)
