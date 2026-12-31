extends "res://tests/gallery_campaign.gd"

func run() -> void:
	Save.path = "user://core_campaign_%s.json" % DisplayServer.get_name()
	if OS.get_cmdline_user_args().has("resume"):
		await resume_core()
	else:
		await enter_core()
	await finish_suite()

func enter_core() -> void:
	var last := Save.Memory.start({})
	last.merge({"arrival_log":true,"gallery_log":true,"ward_log":true,"signal_log":true,
		"lower_log":true,"log":true,"owned1":true,"step":3,"power":true,"door":true,"complete":true},true)
	check(Save.save(last),"archive complete")
	await menu()
	press_button("Continue")
	press_button("Chapter 07   •   The Core")
	await scene_changed
	await ticks(12)
	var archive := current_scene.get_node("Archive")
	var link := current_scene.get_node("Access")
	check(archive.entries.size() == 12 and archive.voice.stream.resource_path.ends_with("city.wav"),"history and Varga")
	await visit(2,12)
	check(Save.load_slot().owned1 and Save.load_slot().owned2,"weapons")
	await visit(5,10.5)
	check(paused and archive.page.get_node("Title").text == "Window lights","operator record")
	key(KEY_LEFT)
	check(archive.page.get_node("Title").text == "06   /   Subject zero","prior record")
	key(KEY_J)
	await visit(3,-2)
	check(not paused and link.power.enabled,"phase locked")
	await visit(-3,7)
	var timer: float = current_scene.get_node("Bastion").clock
	await ticks(100)
	check(paused and current_scene.get_node("Bastion").clock == timer,"combat paused")
	key(KEY_E)
	key(KEY_F)
	check(link.cells == 184,"grid reset")
	key(KEY_E)
	key(KEY_ESCAPE)
	check(Save.load_slot().cells == 179,"partial grid saved")
	current_scene.get_node("Bastion").take_damage(400)
	current_scene.get_node("Player").take_damage(100)
	key(KEY_R)
	await scene_changed
	await ticks(12)
	check(current_scene.get_node("Access").cells == 179 and not current_scene.has_node("Bastion"),"death retry")
	await visit(-3,7)
	for code in [KEY_RIGHT,KEY_RIGHT,KEY_E,KEY_DOWN,KEY_LEFT,KEY_E,KEY_DOWN,KEY_E]:
		key(code)
	check(Save.load_slot().cells == 511,"grid solved")
	await visit(3,-2)
	key(KEY_E)
	key(KEY_F)
	key(KEY_E)
	key(KEY_ESCAPE)
	check(Save.load_slot().rings == 5,"partial phase saved")
	var invalid := Save.load_slot()
	invalid.cells = 0
	check(Save.Core.validate(invalid).is_empty(),"reject impossible phase")
	invalid = Save.load_slot()
	invalid.power = true
	check(Save.Core.validate(invalid).is_empty(),"reject premature unlock")

func resume_core() -> void:
	await menu()
	press_button("Continue")
	await scene_changed
	await ticks(12)
	var archive := current_scene.get_node("Archive")
	var link := current_scene.get_node("Access")
	check(link.rings == 5 and archive.entries.size() == 13 and not current_scene.has_node("Bastion"),"restore partial phase and journal")
	await visit(3,-2)
	for code in [KEY_E,KEY_RIGHT,KEY_E,KEY_E,KEY_E,KEY_RIGHT,KEY_E]:
		key(code)
	if archive.pending:
		archive.voice.finished.emit()
	check(archive.entries.size() == 14 and archive.voice.stream.resource_path.ends_with("dream.wav"),"census and ECHO")
	check(Save.load_slot().power,"link saved")
	await visit(0,-7.7)
	key(KEY_R)
	await scene_changed
	await ticks(12)
	check(current_scene.get_node("Access/Exit").unlocked,"lift restored")
	await visit(0,-10.5)
	await ticks(44)
	check(paused and Save.load_slot().complete,"core complete")
	await frame("core_complete")
	press_button("Main Menu")
	await scene_changed
	await ticks(7)
	press_button("Continue")
	press_button("Replay Chapter 07")
	await scene_changed
	await ticks(12)
	var data := Save.load_slot()
	check(data.owned1 and not data.owned2 and data.cells == 184 and data.rings == 0 and not data.complete,"clean replay")
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(Save.path + ext)
