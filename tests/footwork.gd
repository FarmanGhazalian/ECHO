extends "res://tests/traversal.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/gallery.tscn")
	await scene_changed
	var player := current_scene.get_node("Player")
	var rig := player.get_node("Suit")
	player.pivot.set_process_unhandled_input(false)
	player.pivot.rotation.y = 0
	await ticks(6)
	Input.action_press("forward")
	for running in [false,true]:
		if running:
			Input.action_press("sprint")
		await ticks(20)
		var peak := 0.0
		var contacts := 0
		var boot: Node3D = rig.legs[0][2]
		for i in 42:
			var before := boot.global_position
			await physics_frame
			if before.y < 0.096 and boot.global_position.y < 0.096:
				contacts += 1
				peak = maxf(peak,before.distance_to(boot.global_position))
		print("Sprint ",running," planted frames ",contacts," maximum drift (m) ",peak)
		check(contacts >= 5 and peak < 0.012,"planted boot")
	Input.action_release("forward")
	Input.action_release("sprint")
	await ticks(32)
	check(rig.stride == 0 and rig.sprint == 0,"return to idle")
	await finish_suite()
