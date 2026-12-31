extends "res://tests/ward_combat.gd"

func run() -> void:
	change_scene_to_file("res://scenes/main/signal.tscn")
	await scene_changed
	await ticks(8)
	var player := current_scene.get_node("Player")
	var gate := current_scene.get_node("Access")
	var drone := current_scene.get_node("Pulse")
	var sniper := current_scene.get_node("Lance")
	await visit(player,Vector3(3,0,4))
	check(gate.power.enabled and gate.error_time > 0,"wrong bearing blocked")
	player.position = Vector3(0,0,7.4)
	await ticks(60)
	check(drone.get_node("Chassis").warning.visible and not sniper.exposed,"discharge warning and closed shield")
	player.position = Vector3(-4,0,10)
	await ticks(72)
	check(player.health == 100,"outside ring")
	player.position = Vector3(0,0,7.4)
	await ticks(238)
	check(player.health == 80,"pulse damage")
	await visit(player,Vector3(-2,0,12))
	player.pivot.get_node("Arm").rotation.x = 0
	await kill(player,drone,6)
	await visit(player,Vector3(-3,0,8))
	key(KEY_E)
	key(KEY_E)
	await visit(player,Vector3(3,0,4))
	await ticks(66)
	player.position = Vector3(0,0,0)
	await ticks(54)
	player.position.x = -1.5
	await ticks(16)
	check(absf(sniper.lock.x + 1.5) < 0.01,"early tracking")
	await ticks(38)
	player.position.x = 1.2
	await ticks(45)
	check(player.health == 80,"evade committed aim")
	await ticks(268)
	check(player.health == 45,"lance damage")
	await kill(player,sniper,9)
	await ticks(104)
	await finish_suite()

func kill(player: Node, enemy: Node, count: int) -> void:
	Input.action_press("aim")
	await aim(player,enemy)
	Input.action_press("fire")
	for i in count:
		await aim(player,enemy)
		await ticks(3)
	Input.action_release("fire")
	Input.action_release("aim")
	check(enemy.health == 0,enemy.designation+" destroyed")
