extends "res://tests/responder.gd"

const Campaign = preload("res://scripts/save/campaign.gd")

func run() -> void:
	Campaign.path = "user://relay_test_%d.json" % OS.get_process_id()
	var before := Campaign.load_slot()
	change_scene_to_file("res://tests/relay.tscn")
	await scene_changed
	await ticks(10)
	var access := current_scene.get_node("Access")
	var player := current_scene.get_node("Player")
	check(access.objective.text.contains("transmitter") and access.get_node("Power/Sign").text == "RELAY", "custom route")
	check(current_scene.get_node("Sentinel").detection_range == 3.0,"configured spawn")
	await frame("relay")
	await walk("forward",48)
	key(KEY_E)
	check(current_scene.get_node("Loadout").equipped,"shared pickup")
	await walk("forward",105)
	await walk("left",56)
	check(access.prompt.text.contains("Pair"),"terminal prompt")
	key(KEY_E)
	await ticks(5)
	check(access.reader.enabled and not access.power.enabled,"terminal activated")
	if failed:
		await finish_suite()
		return
	key(KEY_R)
	await ticks(4)
	check(player.position.distance_to(Vector3(-2.8,0,-1.5)) < 0.1,"local checkpoint")
	await walk("right",52)
	await walk("forward",26)
	key(KEY_E)
	await ticks(30)
	check(access.get_node("Door").position.y > 5 and access.objective.text.contains("relay bay"),"timed gate")
	Input.action_press("forward")
	await ticks(70)
	Input.action_release("forward")
	check(current_scene != null and current_scene.name == "Menu","configured exit")
	check(Campaign.load_slot() == before,"campaign unchanged")
	await finish_suite()

func walk(action: String, frames: int) -> void:
	Input.action_press(action)
	await ticks(frames)
	Input.action_release(action)
	await ticks(14)
