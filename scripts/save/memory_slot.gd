extends RefCounted

const Armory = preload("res://scripts/save/armory_slot.gd")

static func start(previous: Dictionary) -> Dictionary:
	var data := {"version":6, "chapter":6, "hp":100, "complete":false, "log":false,
		"arrival_log":previous.get("arrival_log",false), "gallery_log":previous.get("gallery_log",false),
		"ward_log":previous.get("ward_log",false), "signal_log":previous.get("signal_log",false),
		"lower_log":previous.get("lower_log",previous.get("log",false)),
		"power":false, "door":false, "step":0, "flicker":60, "custodian":120,
		"selected":0, "ammo":false}
	Armory.initialize(data)
	for i in [1,2]:
		var initial := "issued%d" % i
		var owned := "owned%d" % i
		data[initial] = previous.get(initial if previous.get("version") == 6 else owned,false)
		data[owned] = data[initial]
	return data

static func validate(data: Dictionary) -> Dictionary:
	if not Armory.valid(data,start({})) or data.chapter != 6 or data.version != 6:
		return {}
	if (data.issued1 and not data.owned1) or (data.issued2 and not data.owned2):
		return {}
	if data.flicker < 0 or data.flicker > 60 or data.custodian < 0 or data.custodian > 120:
		return {}
	if data.step < 0 or data.step > 3 or (data.power and data.step != 3):
		return {}
	if (data.door and not data.power) or (data.complete and not data.door):
		return {}
	return data

static func capture(level: Node, previous: Dictionary, complete: bool) -> Dictionary:
	var data := start(previous)
	data.hp = level.get_node("Player").health
	data.log = not level.get_node("Archive").terminal.enabled
	data.step = level.get_node("Access").step
	for unit in ["Flicker","Custodian"]:
		var enemy := level.get_node_or_null(unit)
		data[unit.to_lower()] = enemy.health if enemy else 0
	data.power = not level.get_node("Access/Power").enabled
	data.door = level.get_node("Access/Exit").unlocked
	data.complete = complete
	Armory.capture(level.get_node("Loadout"),data)
	return data

static func restore(level: Node, data: Dictionary) -> void:
	var player := level.get_node("Player")
	player.health = data.hp
	level.get_node("SectorCheckpoint" if data.step == 3 else "EntryCheckpoint").place(player)
	Armory.restore(level.get_node("Loadout"),data)
	for unit in ["Flicker","Custodian"]:
		var enemy := level.get_node(unit)
		enemy.health = data[unit.to_lower()]
		if enemy.health == 0:
			enemy.queue_free()
	level.get_node("Access").step = data.step
	level.get_node("Access").refresh()
	var archive := level.get_node("Archive")
	archive.include_vault(data)
	archive.restore_records(data.log,data.power)
	level.get_node("Access").restore_progress(data.power,data.door)
