extends "res://tests/traversal.gd"

func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	var gun := current_scene.get_node("Loadout")
	await ticks(8)
	await press("interact")
	check(not gun.equipped, "out of reach")
	Input.action_press("forward")
	await ticks(60)
	Input.action_release("forward")
	await ticks(12)
	check(gun.status.text.contains("Equip"), "prompt")
	await press("interact")
	check(gun.equipped and not gun.pickup.visible and gun.suit.has_node("Model"), "equipped")
	await press("interact")
	check(not gun.pickup.enabled, "single use")
	key(KEY_R)
	await ticks(10)
	check(not current_scene.get_node("Loadout").equipped, "reset")
	quit(int(failed))

func press(action: String) -> void:
	Input.action_press(action)
	await ticks(3)
	Input.action_release(action)
	await ticks(2)
