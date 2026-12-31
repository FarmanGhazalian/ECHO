extends "res://tests/traversal.gd"

const Campaign = preload("res://scripts/save/campaign.gd")

func run() -> void:
	Campaign.path = "user://arrival_test_%d.json" % OS.get_process_id()
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await ticks(10)
	var button := current_scene.get_node("Panel/New Game")
	var click := InputEventMouseButton.new()
	click.position = button.get_global_rect().get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	var motion := InputEventMouseMotion.new()
	motion.position = click.position
	root.push_input(motion,true)
	await ticks(2)
	check(root.gui_get_hovered_control() == button,"menu pointer")
	click.pressed = true
	root.push_input(click,true)
	click = click.duplicate()
	await ticks(2)
	click.pressed = false
	root.push_input(click,true)
	await scene_changed
	await ticks(10)
	check(current_scene.name == "Facility","mouse starts chapter")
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
	check(paused and result.complete and result.robot > 0 and not result.log,"evasion finish with one record")
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(Campaign.path + ext)
	await finish_suite()

func walk(action: String) -> void:
	Input.action_press(action)
	await ticks(56)
	Input.action_release(action)
	await ticks(18)
