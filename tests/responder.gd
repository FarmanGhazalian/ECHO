extends "res://tests/combat.gd"

func frame(label: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var path := "res://.godot/" + label + ".png"
		check(root.get_texture().get_image().save_png(path) == OK,label)

func run() -> void:
	change_scene_to_file("res://scenes/main/facility.tscn")
	await scene_changed
	var player := current_scene.get_node("Player")
	var rig := player.get_node("Suit")
	player.pivot.set_process_unhandled_input(false)
	player.pivot.rotation.y = 0.0
	player.pivot.get_node("Arm").rotation.x = -0.17
	var gun := current_scene.get_node("Loadout")
	await ticks(12)
	check(rig.stride == 0.0 and rig.legs.size() == 2, "idle")
	rig.rotation.y = PI
	await ticks(2)
	await frame("front")
	rig.rotation.y = 0
	Input.action_press("forward")
	await ticks(28)
	check(rig.stride > 0.9 and rig.sprint == 0, "walk")
	var left: Vector3 = rig.legs[0][2].position
	await frame("walk")
	await ticks(20)
	check(left.distance_to(rig.legs[0][2].position) > 0.15,"alternating feet")
	Input.action_press("sprint")
	await ticks(16)
	check(rig.sprint > 0.8, "running")
	await frame("sprint")
	Input.action_release("forward")
	Input.action_release("sprint")
	await ticks(22)
	player.position = Vector3(1.02,0,3.88)
	await ticks(8)
	key(KEY_E)
	await ticks(5)
	check(gun.equipped,"pickup")
	player.position = Vector3(2.48,0,3)
	gun.pivot.get_node("Arm").rotation.x = 0
	Input.action_press("aim")
	await ticks(16)
	check(rig.raised == 1 and rig.arms[0][2].position.distance_to(rig.arms[1][2].position) < 0.15,"two hand grip")
	await frame("aim")
	shoot()
	await ticks(2)
	check(rig.kick > 0 and rig.flash.visible and gun.model.rounds == 7,"recoil")
	await frame("shot")
	await ticks(18)
	check(rig.kick == 0 and not rig.flash.visible,"recovery")
	Input.action_release("aim")
	await ticks(12)
	check(rig.raised == 0,"lowered")
	if DisplayServer.get_name() == "headless":
		OS.delay_msec(220)
	await finish_suite()
