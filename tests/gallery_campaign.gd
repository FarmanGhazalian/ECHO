extends "res://tests/chapter.gd"

func run() -> void:
	Save.path = "user://gallery_campaign_%s.json" % DisplayServer.get_name()
	if OS.get_cmdline_user_args().has("resume"):
		await resume_gallery()
	else:
		await unlock_gallery()
	await finish_suite()

func visit(x: float, z: float) -> void:
	current_scene.get_node("Player").position = Vector3(x,0.05,z)
	await ticks(7)
	key(KEY_E)
	await ticks(5)

func unlock_gallery() -> void:
	var old := Save.DEFAULTS.duplicate()
	old.merge({"log":true,"power":true,"door":true,"complete":true},true)
	check(Save.save(old),"legacy completion")
	await menu()
	press_button("Continue")
	press_button("Chapter 02   •   The Facility")
	await scene_changed
	await ticks(10)
	check(current_scene.name == "Gallery" and Save.load_slot().arrival_log,"unlocked from v1")
	await visit(3.5,12)
	await visit(4,8.5)
	key(KEY_J)
	await visit(-4,10)
	check(Save.load_slot().cell and Save.load_slot().ammo and Save.load_slot().log,"supplies and evidence checkpoint")
	current_scene.get_node("Scout").take_damage(75)
	await visit(-2.7,3.4)
	check(Save.load_slot().power and not Save.load_slot().door,"socket independent of reader")
	await ticks(65)
	await visit(0,-4)
	current_scene.get_node("Sentinel").take_damage(25)
	key(KEY_ESCAPE)
	press_button("Save")
	press_button("Resume")
	check(Save.load_slot().step == 1 and Save.load_slot().robot == 100,"partial lock saved")
	current_scene.get_node("Player").take_damage(100)
	check(paused,"defeat")
	key(KEY_R)
	await scene_changed
	await ticks(10)
	check(not current_scene.has_node("Scout") and current_scene.get_node("Access").step == 1,"retry restores lock and kills")

func resume_gallery() -> void:
	await menu()
	press_button("Continue")
	await scene_changed
	await ticks(68)
	var access := current_scene.get_node("Access")
	check(access.step == 1 and not access.get_node("Relay2").enabled and not access.reader.enabled,"partial relay restored")
	check(current_scene.get_node("Archive").entries.size() == 4 and current_scene.get_node("Loadout").model.reserve == 16,"both chapters' evidence and ammo restored")
	check(current_scene.get_node("Sentinel").health == 100 and not current_scene.has_node("Scout"),"both enemy states")
	await visit(4,-4)
	check(Save.load_slot().step == 0,"mistake saved")
	await visit(0,-4)
	await visit(-4,-4)
	await visit(4,-4)
	check(Save.load_slot().step == 3 and not Save.load_slot().door,"reader armed")
	await visit(0,-7.7)
	check(Save.load_slot().door,"lift saved")
	key(KEY_R)
	await scene_changed
	await ticks(10)
	access = current_scene.get_node("Access")
	check(access.get_node("Exit").unlocked and not access.reader.enabled,"open lift restored")
	current_scene.get_node("Player").position = Vector3(0,0,-10.65)
	await ticks(40)
	check(paused and Save.load_slot().complete,"chapter two complete")
	await frame("gallery_complete")
	press_button("Main Menu")
	await scene_changed
	await ticks(6)
	press_button("Continue")
	press_button("Replay Chapter 02")
	await scene_changed
	await ticks(10)
	check(Save.load_slot() == Save.gallery_start(true),"clean replay with prior evidence")
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(Save.path + ext)
