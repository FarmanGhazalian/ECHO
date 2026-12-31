extends RefCounted

const WEAPONS := [preload("res://data/weapons/k9.tres"),preload("res://data/weapons/rifle.tres"),preload("res://data/weapons/shotgun.tres")]

static func start(previous: Dictionary) -> Dictionary:
	var data := {"version":3, "chapter":3, "hp":100, "complete":false,
		"arrival_log":previous.arrival_log, "gallery_log":previous.get("gallery_log",previous.log),
		"log":false, "power":false, "door":false, "isolated":false, "inlet":0, "outlet":0,
		"stalker":175, "matron":225, "selected":0, "ammo":false}
	for i in WEAPONS.size():
		data["owned%d" % i] = i == 0
		data["rounds%d" % i] = WEAPONS[i].capacity
		data["reserve%d" % i] = WEAPONS[i].starting_reserve
	return data

static func validate(data: Dictionary) -> Dictionary:
	var schema := start({"arrival_log":false,"log":false})
	for key in schema:
		var value = data.get(key)
		if schema[key] is bool:
			if not value is bool:
				return {}
		elif not (value is int or value is float) or int(value) != value:
			return {}
		else:
			data[key] = int(value)
	if data.chapter != 3 or data.hp < 1 or data.hp > 100 or not data.owned0:
		return {}
	if data.stalker < 0 or data.stalker > 175 or data.matron < 0 or data.matron > 225:
		return {}
	if data.inlet not in [0,1,2] or data.outlet not in [0,1,2]:
		return {}
	if data.power and (data.inlet != 2 or data.outlet != 1):
		return {}
	if (data.isolated and not data.power) or (data.door and not data.isolated) or (data.complete and not data.door):
		return {}
	if data.selected not in [0,1,2] or not data["owned%d" % data.selected]:
		return {}
	for i in WEAPONS.size():
		var spec = WEAPONS[i]
		var rounds: int = data["rounds%d" % i]
		var reserve: int = data["reserve%d" % i]
		if rounds < 0 or rounds > spec.capacity or reserve < 0 or reserve > spec.starting_reserve + (spec.pickup_rounds if i == 0 and data.ammo else 0):
			return {}
	return data

static func capture(level: Node, previous: Dictionary, complete: bool) -> Dictionary:
	var data := start(previous)
	var gear := level.get_node("Loadout")
	var gate := level.get_node("Access")
	data.hp = level.get_node("Player").health
	data.log = not level.get_node("Archive").terminal.enabled
	data.inlet = gate.levels[0]
	data.outlet = gate.levels[1]
	data.power = not gate.power.enabled
	data.isolated = gate.isolated
	data.door = gate.get_node("Exit").unlocked
	data.complete = complete
	for unit in ["Stalker","Matron"]:
		var enemy := level.get_node_or_null(unit)
		data[unit.to_lower()] = enemy.health if enemy else 0
	data.selected = gear.selected
	data.ammo = not gear.ammo.enabled
	for i in WEAPONS.size():
		data["owned%d" % i] = gear.guns[i].get_parent() == gear.suit
		data["rounds%d" % i] = gear.guns[i].rounds
		data["reserve%d" % i] = gear.guns[i].reserve
	return data

static func restore(level: Node, data: Dictionary) -> void:
	var gear := level.get_node("Loadout")
	var gate := level.get_node("Access")
	var player := level.get_node("Player")
	player.health = data.hp
	level.get_node("SectorCheckpoint" if data.power else "EntryCheckpoint").place(player)
	gear.pickup.enabled = false
	gear.pickup.used.emit()
	for i in WEAPONS.size():
		if i > 0 and data["owned%d" % i]:
			gear._take(i)
		gear.guns[i].rounds = data["rounds%d" % i]
		gear.guns[i].reserve = data["reserve%d" % i]
	gear._select(data.selected)
	if data.ammo:
		gear.ammo.enabled = false
		gear.ammo.hide()
	for unit in ["Stalker","Matron"]:
		var enemy := level.get_node(unit)
		enemy.health = data[unit.to_lower()]
		if enemy.health == 0:
			enemy.queue_free()
	var archive := level.get_node("Archive")
	archive.include_history(data.arrival_log,data.gallery_log)
	archive.restore_records(data.log,data.power)
	gate.levels = [data.inlet,data.outlet]
	gate.isolated = data.isolated
	gate.resumed = data.power
	gate._refresh()
	gate.restore_progress(data.power,data.door)
