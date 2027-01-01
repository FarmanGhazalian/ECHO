extends "res://tests/responder.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/survival.tscn")
	await scene_changed
	var player := current_scene.get_node("Player")
	var suit := player.get_node("Suit")
	var gear := current_scene.get_node("Loadout")
	player.pivot.set_process_unhandled_input(false)
	player.pivot.rotation.y = 0
	Input.action_press("aim")
	await ticks(16)
	for action in ["left","right","back","forward"]:
		Input.action_press(action)
		var separation := 1.0
		var error := 0.0
		for i in 30:
			await physics_frame
			separation = minf(separation,suit.legs[1][2].position.x-suit.legs[0][2].position.x)
			error = maxf(error,suit.arms[0][2].position.distance_to(suit.stance.hand(0)))
		print(action," spacing ",separation," grip error ",error)
		check(separation >= 0.14 and error < 0.045,action+" foot clearance and support")
		Input.action_release(action)
		await ticks(10)
	var before: Vector3 = suit.weapon.position
	shoot()
	await ticks(2)
	check(suit.weapon.position.z > before.z and suit.flash.visible,"rifle recoil")
	key(KEY_F)
	await ticks(34)
	check(suit.arms[0][2].position.y < 1.12 and suit.stance.reload_weight > 0.9,"reach for magazine")
	await ticks(72)
	check(gear.model.rounds == 18 and suit.stance.reload_weight == 0,"reload return")
	Input.action_release("aim")
	await finish_suite()
