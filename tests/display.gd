extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, description: String) -> void:
	print(description," ",ok)
	failed = failed or not ok

func settle() -> void:
	for i in 16:
		await process_frame

func run() -> void:
	if not "--display-test" in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		quit(2)
		return
	change_scene_to_file("res://scenes/main/menu.tscn")
	await scene_changed
	await settle()
	var video := root.get_node("DisplayOptions")
	var panel := current_scene.get_node("Panel")
	check(panel.get_global_rect().end.y <= 648,"home fits")
	panel.get_node("Display").pressed.emit()
	for expected in [Vector2i(1280,720),Vector2i(960,540),Vector2i(1152,648)]:
		panel.get_child(3).pressed.emit()
		await settle()
		check(root.size == expected,"window %s" % expected)
	panel.get_child(2).pressed.emit()
	await settle()
	check(root.mode == Window.MODE_FULLSCREEN,"fullscreen")
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_F11
	root.push_input(key)
	await settle()
	check(root.mode == Window.MODE_WINDOWED and not panel.get_child(3).disabled,"F11 windowed")
	panel.get_child(4).pressed.emit()
	panel.get_child(5).pressed.emit()
	await settle()
	check(is_equal_approx(root.scaling_3d_scale,0.8) and not video.visible,"performance")
	var cfg := ConfigFile.new()
	check(cfg.load(video.path) == OK and not cfg.get_value("video","cinematic",true) and not cfg.get_value("video","vsync",true),"preferences written")
	DirAccess.remove_absolute(video.path)
	change_scene_to_file("res://scenes/main/gallery.tscn")
	await scene_changed
	await settle()
	check(current_scene.has_node("Player"),"performance gameplay")
	quit(int(failed))
