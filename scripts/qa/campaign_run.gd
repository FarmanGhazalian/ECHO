extends Node

# Deterministic release check. Only started with -- --verify-campaign.

var failed := false

func _ready() -> void:
	Campaign.path = "user://arrival_test_%d.json" % OS.get_process_id()
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print(label, " ", ok)
	failed = failed or not ok
	if failed:
		get_tree().quit(1)

func ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	get_tree().root.push_input(event)
	event = event.duplicate()
	event.pressed = false
	get_tree().root.push_input(event)

const Campaign = preload("res://scripts/save/campaign.gd")

func run() -> void:
	await ticks(10)
	var button := get_tree().current_scene.get_node("Panel/New Game")
	var click := InputEventMouseButton.new()
	click.position = button.get_global_rect().get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	var motion := InputEventMouseMotion.new()
	motion.position = click.position
	get_tree().root.push_input(motion,true)
	await ticks(2)
	check(get_tree().root.gui_get_hovered_control() == button,"menu pointer")
	click.pressed = true
	get_tree().root.push_input(click,true)
	click = click.duplicate()
	await ticks(2)
	click.pressed = false
	get_tree().root.push_input(click,true)
	await get_tree().scene_changed
	await ticks(10)
	get_tree().current_scene.get_node("Player/Pivot").set_process_unhandled_input(false)
	get_tree().current_scene.get_node("Player/Pivot").rotation.y = 0
	check(get_tree().current_scene.name == "Facility","mouse starts chapter")
	Input.action_press("forward")
	Input.action_press("sprint")
	await ticks(165)
	Input.action_release("sprint")
	Input.action_release("forward")
	await ticks(18)
	await walk("left")
	key(KEY_E)
	await ticks(6)
	check(Campaign.load_slot().power,"power milestone")
	await walk("right")
	key(KEY_E)
	await ticks(65)
	check(Campaign.load_slot().door,"door milestone")
	Input.action_press("forward")
	await ticks(82)
	Input.action_release("forward")
	var result := Campaign.load_slot()
	check(get_tree().paused and result.complete and result.robot > 0 and not result.log,"evasion finish with one record")
	await ticks(15)
	get_tree().current_scene.find_child("Chapter 02   •   The Facility",true,false).pressed.emit()
	await get_tree().scene_changed
	get_tree().current_scene.get_node("Player/Pivot").set_process_unhandled_input(false)
	await ticks(12)
	var access := get_tree().current_scene.get_node("Access")
	var player := get_tree().current_scene.get_node("Player")
	check(get_tree().current_scene.get_node("Loadout").equipped,"K9 issued")
	await move_for("forward",40)
	await move_for("left",40)
	key(KEY_E)
	check(not access.get_node("Cell").enabled,"cell collected")
	await move_for("right",13)
	await move_for("forward",66)
	key(KEY_E)
	await ticks(65)
	check(not access.power.enabled and not access.reader.enabled,"bulkhead powered and lift locked")
	await move_for("right",27)
	await move_for("forward",74)
	key(KEY_E)
	check(access.step == 1,"middle relay")
	await move_for("left",40)
	key(KEY_E)
	check(access.step == 2,"west relay")
	await move_for("right",80)
	key(KEY_E)
	check(access.reader.enabled,"east relay")
	await move_for("left",40)
	await move_for("forward",37)
	key(KEY_E)
	await ticks(62)
	check(access.get_node("Exit").unlocked,"lift unlocked")
	Input.action_press("forward")
	await ticks(58)
	Input.action_release("forward")
	await ticks(24)
	var end := Campaign.load_slot()
	check(get_tree().paused and end.version == 2 and end.complete,"both chapters finished")
	await ticks(12)
	get_tree().current_scene.find_child("Chapter 03   •   Containment",true,false).pressed.emit()
	await get_tree().scene_changed
	get_tree().current_scene.get_node("Player/Pivot").set_process_unhandled_input(false)
	await ticks(18)
	var gate := get_tree().current_scene.get_node("Access")
	player = get_tree().current_scene.get_node("Player")
	await move_for("forward",90)
	await move_for("left",30)
	key(KEY_E)
	key(KEY_E)
	await move_for("right",60)
	key(KEY_E)
	check(gate.levels == [2,1],"balanced valves")
	await move_for("left",30)
	await move_for("forward",16)
	key(KEY_E)
	await ticks(66)
	check(not gate.power.enabled and not gate.reader.enabled,"seal opens ward")
	await move_for("forward",84)
	key(KEY_E)
	check(not gate.isolated and gate.timer > 0,"occupied bed protected")
	await move_for("right",40)
	key(KEY_E)
	check(gate.reader.enabled,"empty bed isolated")
	await move_for("left",40)
	await move_for("forward",27)
	key(KEY_E)
	await ticks(65)
	check(gate.get_node("Exit").unlocked,"lift released")
	Input.action_press("forward")
	await ticks(60)
	Input.action_release("forward")
	await ticks(24)
	var ward := Campaign.load_slot()
	check(get_tree().paused and ward.version == 3 and ward.complete,"all three chapters completed")
	await ticks(12)
	get_tree().current_scene.find_child("Chapter 04   •   The Signal",true,false).pressed.emit()
	await get_tree().scene_changed
	get_tree().current_scene.get_node("Player/Pivot").set_process_unhandled_input(false)
	await ticks(20)
	var link := get_tree().current_scene.get_node("Access")
	var responder := get_tree().current_scene.get_node("Player")
	await move_for("forward",60)
	await move_for("left",30)
	for i in 3:
		key(KEY_E)
		await ticks(5)
	check(link.bearing == 135,"aligned")
	await move_for("right",60)
	await move_for("forward",40)
	key(KEY_E)
	await ticks(65)
	check(not link.power.enabled,"carrier")
	await move_for("left",30)
	await move_for("forward",80)
	await move_for("left",30)
	key(KEY_E)
	await ticks(3)
	check(link.decoding and get_tree().paused,"decoder")
	if not link.decoding:
		await finish_suite()
		return
	key(KEY_RIGHT)
	check(link.reply.is_empty(),"mismatch")
	for code in [KEY_LEFT,KEY_LEFT,KEY_RIGHT,KEY_RIGHT,KEY_LEFT]:
		key(code)
		await ticks(3)
	check(link.reader.enabled and not get_tree().paused,"reply accepted")
	await move_for("right",30)
	await move_for("forward",37)
	key(KEY_E)
	await ticks(65)
	check(link.get_node("Exit").unlocked,"distress call")
	Input.action_press("forward")
	await ticks(64)
	Input.action_release("forward")
	await ticks(24)
	var roof := Campaign.load_slot()
	check(get_tree().paused and roof.version == 4 and roof.complete,"all four chapters completed")
	await ticks(12)
	get_tree().current_scene.find_child("Chapter 05   •   The Lower Sector",true,false).pressed.emit()
	await get_tree().scene_changed
	get_tree().current_scene.get_node("Player/Pivot").set_process_unhandled_input(false)
	await ticks(20)
	var hero := get_tree().current_scene.get_node("Player")
	var choir := get_tree().current_scene.get_node("Choir")

	await move_for("forward",20)
	await move_for("left",20)
	key(KEY_E)
	await move_for("right",20)
	await move_for("forward",60)

	var offset: Vector3 = choir.get_node("Heart").global_position - hero.position
	offset.y = 0
	hero.pivot.rotation.y = atan2(-offset.x,-offset.z) + asin(0.52/offset.length())
	hero.pivot.get_node("Arm").rotation.x = 0.1
	Input.action_press("aim")
	await ticks(18)
	for stage in [480,0]:
		Input.action_press("fire")
		await ticks(84)
		Input.action_release("fire")
		check(choir.health == stage,"rifle burst into exposed core")
		if stage == 480:
			key(KEY_F)
			await ticks(195)

	Input.action_release("aim")
	hero.pivot.rotation.y = 0
	hero.pivot.get_node("Arm").rotation.x = 0
	await ticks(25)
	await move_for("forward",137)
	await move_for("left",30)
	key(KEY_E)
	await move_for("right",30)
	key(KEY_E)
	await ticks(65)
	check(get_tree().current_scene.get_node("Access/Exit").unlocked,"memory lift")
	await move_for("forward",57)

	var lower := Campaign.load_slot()
	check(get_tree().paused and lower.version == 5 and lower.complete,"all five chapters completed")
	await ticks(12)
	get_tree().current_scene.find_child("Chapter 06   •   Lost Memories",true,false).pressed.emit()
	await get_tree().scene_changed
	get_tree().current_scene.get_node("Player/Pivot").set_process_unhandled_input(false)
	await ticks(20)
	var recall := get_tree().current_scene.get_node("Access")

	await move_for("forward",80)
	key(KEY_E)
	check(get_tree().paused and recall.selected == 1,"ring")
	check(recall.image.texture.region.position.y < 10,"scanner frame")
	await ticks(34)

	key(KEY_E)
	await move_for("right",40)
	key(KEY_E)
	await ticks(35)

	key(KEY_E)
	await move_for("left",80)
	key(KEY_E)
	key(KEY_E)
	check(recall.step == 3,"chronology")
	await move_for("right",10)
	await move_for("forward",80)
	key(KEY_E)
	check(get_tree().paused and recall.verifying,"review")
	key(KEY_E)
	check(recall.power.enabled,"wrong memory rejected")
	key(KEY_LEFT)
	await ticks(35)

	check(recall.image.texture.region.position.y > 400 and recall.image.texture.region.position.y < 800,"helicopter frame")
	key(KEY_E)
	check(not get_tree().paused and recall.reader.enabled,"flight rejected")
	await move_for("right",30)
	await move_for("forward",57)
	key(KEY_E)
	await ticks(65)
	check(recall.get_node("Exit").unlocked,"core")
	await move_for("forward",57)

	var memory := Campaign.load_slot()
	check(get_tree().paused and memory.version == 6 and memory.complete,"all six chapters completed")
	await ticks(12)
	get_tree().current_scene.find_child("Chapter 07   •   The Core",true,false).pressed.emit()
	await get_tree().scene_changed
	get_tree().current_scene.get_node("Player/Pivot").set_process_unhandled_input(false)
	await ticks(20)
	var grid := get_tree().current_scene.get_node("Access")

	await move_for("forward",70)
	await move_for("left",30)
	key(KEY_E)
	check(get_tree().paused and grid.viewing,"switchboard")
	await ticks(6)

	for code in [KEY_E,KEY_RIGHT,KEY_RIGHT,KEY_E,KEY_DOWN,KEY_LEFT,KEY_E,KEY_DOWN,KEY_E]:
		key(code)
	check(not get_tree().paused and grid.cells == 511,"grid powered")
	await move_for("right",60)
	await move_for("forward",90)
	key(KEY_E)
	check(get_tree().paused and grid.adjusting,"phase lock")
	await ticks(6)

	for code in [KEY_E,KEY_E,KEY_RIGHT,KEY_E,KEY_E,KEY_E,KEY_RIGHT,KEY_E]:
		key(code)
	check(not get_tree().paused and grid.reader.enabled,"synchronised")
	await move_for("left",30)
	await move_for("forward",57)
	key(KEY_E)
	await ticks(65)
	check(grid.get_node("Exit").unlocked,"interface")
	await move_for("forward",57)

	var final_slot := Campaign.load_slot()
	check(get_tree().paused and final_slot.version == 7 and final_slot.complete,"all seven chapters completed")
	await ticks(12)
	get_tree().current_scene.find_child("Chapter 08   •   ECHO",true,false).pressed.emit()
	await get_tree().scene_changed
	get_tree().current_scene.get_node("Player/Pivot").set_process_unhandled_input(false)
	await ticks(20)
	hero = get_tree().current_scene.get_node("Player")
	var aegis := get_tree().current_scene.get_node("Aegis")

	await move_for("forward",20)
	await move_for("left",20)
	key(KEY_E)
	key(KEY_2)
	await move_for("right",20)
	await move_for("forward",60)

	offset = aegis.get_node("Heart").global_position - hero.position
	offset.y = 0
	hero.pivot.rotation.y = atan2(-offset.x,-offset.z) + asin(0.52/offset.length())
	hero.pivot.get_node("Arm").rotation.x = 0.1
	Input.action_press("aim")
	await ticks(18)
	for stage in [960,480,0]:
		Input.action_press("fire")
		await ticks(84)
		Input.action_release("fire")
		check(aegis.health == stage,"rifle burst into exposed core")
		if stage > 0:
			key(KEY_F)
			await ticks(195)

	Input.action_release("aim")
	hero.pivot.rotation.y = 0
	hero.pivot.get_node("Arm").rotation.x = 0
	await ticks(25)
	await move_for("forward",137)
	await move_for("left",30)
	key(KEY_E)
	await move_for("right",30)
	key(KEY_E)
	await ticks(10)
	check(get_tree().paused and get_tree().current_scene.decision != null,"choice unlocked")

	for outcome in ["Destroy ECHO","Shut Down ECHO","Merge with ECHO"]:
		get_tree().current_scene.find_child(outcome,true,false).pressed.emit()
		await ticks(6)
		get_tree().current_scene.find_child("Confirm",true,false).pressed.emit()
		await ticks(45)
		var saved_result := Campaign.load_slot()
		check(get_tree().paused and saved_result.version == 8 and saved_result.complete,outcome)
		if outcome != "Merge with ECHO":
			get_tree().current_scene.find_child("Revisit decision",true,false).pressed.emit()
			await get_tree().scene_changed
			await ticks(20)
			key(KEY_E)
			await ticks(8)
	check(Campaign.load_slot().unlocked == 7,"all eight chapters and three endings completed")
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(Campaign.path + ext)
	await finish_suite()

func walk(action: String) -> void:
	Input.action_press(action)
	await ticks(56)
	Input.action_release(action)
	await ticks(18)

func finish_suite() -> void:
	# Give the audio mixer time to release playing streams after the scene exits.
	get_tree().unload_current_scene()
	await get_tree().process_frame
	if DisplayServer.get_name() == "headless":
		OS.delay_msec(180)
	get_tree().quit(int(failed))

func move_for(action: String, frames: int) -> void:
	Input.action_press(action)
	Input.action_press("sprint")
	await ticks(frames)
	Input.action_release(action)
	Input.action_release("sprint")
	await ticks(21)
