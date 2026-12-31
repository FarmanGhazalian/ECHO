extends RefCounted

const Armory = preload("res://scripts/save/armory_slot.gd")

static func start(previous: Dictionary) -> Dictionary:
	var data := {"version":3, "chapter":3, "hp":100, "complete":false,
		"arrival_log":previous.arrival_log, "gallery_log":previous.get("gallery_log",previous.log),
		"log":false, "power":false, "door":false, "isolated":false, "inlet":0, "outlet":0,
		"stalker":175, "matron":225, "selected":0, "ammo":false}
	Armory.initialize(data)
	return data

static func validate(data: Dictionary) -> Dictionary:
	var schema := start({"arrival_log":false,"log":false})
	if not Armory.valid(data,schema) or data.chapter != 3:
		return {}
	if data.stalker < 0 or data.stalker > 175 or data.matron < 0 or data.matron > 225:
		return {}
	if data.inlet not in [0,1,2] or data.outlet not in [0,1,2]:
		return {}
	if data.power and (data.inlet != 2 or data.outlet != 1):
		return {}
	if (data.isolated and not data.power) or (data.door and not data.isolated) or (data.complete and not data.door):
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
	Armory.capture(gear,data)
	return data

static func restore(level: Node, data: Dictionary) -> void:
	var gear := level.get_node("Loadout")
	var gate := level.get_node("Access")
	var player := level.get_node("Player")
	player.health = data.hp
	level.get_node("SectorCheckpoint" if data.power else "EntryCheckpoint").place(player)
	Armory.restore(gear,data)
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
