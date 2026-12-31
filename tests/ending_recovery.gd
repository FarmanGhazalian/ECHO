extends "res://tests/gallery_campaign.gd"

func run() -> void:
	Save.path = "user://ending_recovery_%s.json" % DisplayServer.get_name()
	if not OS.get_cmdline_user_args().has("resume"):
		var last := Save.Finale.start({})
		last.merge({"awake":true,"aegis":0,"power":true,"unlocked":3},true)
		check(Save.save(last),"decision checkpoint")
		await menu()
		press_button("Continue")
		await scene_changed
		await ticks(16)
		key(KEY_E)
		await ticks(6)
		press_button("Merge with ECHO")
		press_button("Confirm")
		await ticks(36)
		check(Save.load_slot().unlocked == 7,"all three earned")
	else:
		await menu()
		press_button("Continue")
		check(Save.checkpoint.ending == 3 and Save.checkpoint.unlocked == 7,"epilogue survived restart")
		press_button("Main Menu")
		press_button("New Game")
		press_button("Keep progress")
		check(Save.load_slot().ending == 3,"cancel keeps finale")
		press_button("New Game")
		press_button("Start Chapter 01")
		await scene_changed
		await ticks(12)
		check(Save.load_slot() == Save.DEFAULTS and current_scene.has_node("Sentinel"),"new campaign after ending")
		for ext in ["",".bak"]:
			DirAccess.remove_absolute(Save.path + ext)
	await finish_suite()
