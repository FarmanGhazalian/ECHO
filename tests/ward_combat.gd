extends "res://tests/responder.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/containment.tscn")
	await scene_changed
	await ticks(12)
	var player := current_scene.get_node("Player")
	var gate := current_scene.get_node("Access")
	var stalker := current_scene.get_node("Stalker")
	var matron := current_scene.get_node("Matron")
	await visit(player,Vector3(-2,0,12))
	await visit(player,Vector3(2,0,12))
	check(current_scene.get_node("Loadout").selected == 2,"both racks")
	player.position = Vector3(0,0,9)
	player.pivot.get_node("Arm").rotation.x = 0
	await ticks(117)
	check(player.health == 70 and not matron.exposed,"claw strike and isolation")
	await frame("stalker")
	Input.action_press("aim")
	for i in 2:
		await aim(player,stalker)
		shoot()
		await ticks(54)
	check(stalker.health == 0,"two shotgun blasts")
	Input.action_release("aim")
	await visit(player,Vector3(0,0,3.4))
	check(gate.power.enabled and gate.timer > 0,"wrong pressure")
	await visit(player,Vector3(-3,0,5))
	key(KEY_E)
	await visit(player,Vector3(3,0,5))
	await visit(player,Vector3(0,0,3.4))
	await ticks(60)
	player.position = Vector3(0,0,-1.5)
	key(KEY_2)
	Input.action_press("aim")
	await aim(player,matron)
	Input.action_press("fire")
	for i in 13:
		await aim(player,matron)
		await ticks(3)
	Input.action_release("fire")
	Input.action_release("aim")
	check(matron.health == 0,"rifle defeats Matron")
	var hp: int = player.health
	check(not current_scene.get_node("Coolant").active,"safe crossing")
	await ticks(140)
	check(player.health == hp-20,"one vent hit per burst")
	await ticks(70)
	await finish_suite()

func visit(player: Node, at: Vector3) -> void:
	player.position = at
	await ticks(6)
	key(KEY_E)
	await ticks(3)

func aim(player: Node, enemy: Node) -> void:
	var offset: Vector3 = enemy.position-player.position
	player.pivot.rotation.y = atan2(-offset.x,-offset.z)+asin(0.52/offset.length())
	await ticks(4)
