extends "res://tests/responder.gd"

const Save = preload("res://scripts/save/campaign.gd")

func press_button(label: String) -> void:
	var button := current_scene.find_child(label,true,false) as Button
	if label == "Save":
		button = current_scene.get_node("HUD/Actions/Save")
	check(button != null and button.is_visible_in_tree() and not button.disabled,label)
	if button:
		button.pressed.emit()

func menu() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await ticks(8)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var second := args.has("resume")
	Save.path = "user://phase6_%s.json" % ("render" if DisplayServer.get_name() != "headless" else "logic")
	if not second:
		for ext in ["",".bak",".tmp"]:
			DirAccess.remove_absolute(Save.path + ext)
	await menu()
	if second:
		await resume_campaign()
	else:
		await start_campaign()
	await finish_suite()

func start_campaign() -> void:
	check(current_scene.get_node("Panel/Continue").disabled,"empty slot")
	await ticks(70)
	await frame("title")
	press_button("Controls")
	press_button("Back")
	press_button("Credits")
	press_button("Back")
	press_button("New Game")
	await scene_changed
	await ticks(10)
	var player := current_scene.get_node("Player")
	player.position = Vector3(-3,0,1.8)
	await ticks(6)
	key(KEY_E)
	await ticks(4)
	key(KEY_J)
	player.position = Vector3(0.8,0,3.8)
	await ticks(6)
	key(KEY_E)
	await ticks(4)
	player.position = Vector3(3.4,0,3.2)
	await ticks(6)
	key(KEY_E)
	await ticks(4)
	check(Save.load_slot().log and Save.load_slot().reserve == 16,"log and supplies")
	player.position = Vector3(-2.1,0,-1.2)
	player.pivot.get_node("Arm").rotation.x = 0
	Input.action_press("aim")
	await ticks(48)
	var bot := current_scene.get_node("Sentinel")
	for i in 5:
		var offset: Vector3 = bot.position - player.position
		player.pivot.rotation.y = atan2(-offset.x,-offset.z) + asin(0.52 / offset.length())
		await ticks(4)
		shoot()
		await ticks(15)
	Input.action_release("aim")
	check(Save.load_slot().robot == 0,"enemy checkpoint")
	await ticks(105)
	player.position = Vector3(-3,0,-7.5)
	await ticks(8)
	key(KEY_E)
	await ticks(6)
	player.take_damage(25)
	key(KEY_ESCAPE)
	await ticks(4)
	press_button("Save")
	await frame("pause")
	check(Save.load_slot().hp == 75 and Save.load_slot().power,"manual save")
	press_button("Resume")
	player.take_damage(100)
	await ticks(3)
	press_button("Retry")
	await scene_changed
	await ticks(8)
	check(current_scene.get_node("Player").health == 75,"death retry")
	key(KEY_ESCAPE)
	press_button("Home")
	await scene_changed
	await ticks(5)
	press_button("New Game")
	press_button("Keep progress")
	check(Save.load_slot().hp == 75,"cancel overwrite")

func resume_campaign() -> void:
	press_button("Continue")
	await scene_changed
	await ticks(12)
	var gun := current_scene.get_node("Loadout")
	check(gun.equipped and gun.model.rounds == 3 and gun.model.reserve == 16 and not gun.ammo.enabled,"weapon restored")
	check(current_scene.get_node("Archive").entries.size() == 2,"records restored")
	check(not current_scene.has_node("Sentinel") and current_scene.get_node("Player").health == 75,"enemy and HP restored")
	Input.action_press("forward")
	await ticks(64)
	Input.action_release("forward")
	await ticks(14)
	key(KEY_E)
	await ticks(65)
	check(Save.load_slot().door,"door saved")
	key(KEY_R)
	await scene_changed
	await ticks(10)
	check(current_scene.get_node("Access/Door").position.y > 5,"door restored")
	Input.action_press("forward")
	await ticks(135)
	Input.action_release("forward")
	await ticks(70)
	check(paused and Save.load_slot().complete,"completion saved")
	await frame("complete")
	press_button("Main Menu")
	await scene_changed
	await ticks(5)
	press_button("Continue")
	check(current_scene.has_node("Panel/Replay Chapter 01"),"completed summary")
	press_button("Replay Chapter 01")
	await scene_changed
	await ticks(10)
	check(Save.load_slot() == Save.DEFAULTS and current_scene.has_node("Sentinel"),"clean replay")
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(Save.path + ext)
