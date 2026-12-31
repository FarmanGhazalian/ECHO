extends RefCounted

const Armory = preload("res://scripts/save/armory_slot.gd")
const Uplink = preload("res://scripts/mission/uplink.gd")

static func start(previous: Dictionary) -> Dictionary:
	var data := {"version":4, "chapter":4, "hp":100, "complete":false, "log":false,
		"arrival_log":previous.get("arrival_log",false), "gallery_log":previous.get("gallery_log",false),
		"ward_log":previous.get("ward_log",previous.get("log",false)),
		"power":false, "door":false, "bearing":0, "pulses":0, "pulse":100, "lance":150,
		"selected":0, "ammo":false}
	Armory.initialize(data)
	for i in [1,2]:
		var initial := "issued%d" % i
		var owned := "owned%d" % i
		data[initial] = previous.get(initial,previous.get(owned,false))
		data[owned] = data[initial]
	return data

static func validate(data: Dictionary) -> Dictionary:
	if not Armory.valid(data,start({})) or data.chapter != 4:
		return {}
	if (data.issued1 and not data.owned1) or (data.issued2 and not data.owned2):
		return {}
	if data.pulse < 0 or data.pulse > 100 or data.lance < 0 or data.lance > 150:
		return {}
	if data.bearing < 0 or data.bearing >= 360 or data.bearing % 45 != 0:
		return {}
	if data.pulses < 0 or data.pulses > Uplink.INCOMING.length():
		return {}
	if (data.power and data.bearing != Uplink.BEARING) or (data.pulses > 0 and not data.power):
		return {}
	if (data.door and data.pulses != Uplink.INCOMING.length()) or (data.complete and not data.door):
		return {}
	return data

static func capture(level: Node, previous: Dictionary, complete: bool) -> Dictionary:
	var data := start(previous)
	var link := level.get_node("Access")
	data.hp = level.get_node("Player").health
	data.log = not level.get_node("Archive").terminal.enabled
	data.bearing = link.bearing
	data.pulses = link.reply.length()
	data.power = not link.power.enabled
	data.door = link.get_node("Exit").unlocked
	data.complete = complete
	for unit in ["Pulse","Lance"]:
		var enemy := level.get_node_or_null(unit)
		data[unit.to_lower()] = enemy.health if enemy else 0
	Armory.capture(level.get_node("Loadout"),data)
	return data

static func restore(level: Node, data: Dictionary) -> void:
	var player := level.get_node("Player")
	player.health = data.hp
	level.get_node("SectorCheckpoint" if data.power else "EntryCheckpoint").place(player)
	Armory.restore(level.get_node("Loadout"),data)
	for unit in ["Pulse","Lance"]:
		var enemy := level.get_node(unit)
		enemy.health = data[unit.to_lower()]
		if enemy.health == 0:
			enemy.queue_free()
	var archive := level.get_node("Archive")
	archive.include_prior(data.arrival_log,data.gallery_log,data.ward_log)
	archive.restore_records(data.log,data.power)
	var link := level.get_node("Access")
	link.bearing = data.bearing
	link.reply = Uplink.INCOMING.reverse().left(data.pulses)
	link.resumed = data.power
	link.refresh()
	link.restore_progress(data.power,data.door)
