extends RefCounted

const Armory = preload("res://scripts/save/armory_slot.gd")
const Boss = preload("res://scripts/ai/choir.gd")

static func start(previous: Dictionary) -> Dictionary:
	var data := {"version":5, "chapter":5, "hp":100, "complete":false, "log":false,
		"arrival_log":previous.get("arrival_log",false), "gallery_log":previous.get("gallery_log",false),
		"ward_log":previous.get("ward_log",false), "signal_log":previous.get("signal_log",previous.get("log",false)),
		"power":false, "door":false, "awake":false, "choir":Boss.MAX_HP, "guard":0,
		"selected":0, "ammo":false}
	Armory.initialize(data)
	for i in [1,2]:
		var initial := "issued%d" % i
		var owned := "owned%d" % i
		data[initial] = previous.get(initial if previous.get("version") == 5 else owned,false)
		data[owned] = data[initial]
	return data

static func validate(data: Dictionary) -> Dictionary:
	if not Armory.valid(data,start({})) or data.chapter != 5 or data.version != 5:
		return {}
	if (data.issued1 and not data.owned1) or (data.issued2 and not data.owned2):
		return {}
	if data.choir < 0 or data.choir > Boss.MAX_HP:
		return {}
	if data.guard < 0 or data.guard > (75 if data.choir > Boss.HALF else 100):
		return {}
	if not data.awake and (data.choir != Boss.MAX_HP or data.guard != 0):
		return {}
	if (data.choir == 0 and data.guard != 0) or (data.power and data.choir != 0):
		return {}
	if (data.door and not data.power) or (data.complete and not data.door):
		return {}
	return data

static func capture(level: Node, previous: Dictionary, complete: bool) -> Dictionary:
	var data := start(previous)
	var boss := level.get_node("Choir")
	data.hp = level.get_node("Player").health
	data.log = not level.get_node("Archive").terminal.enabled
	data.awake = boss.state != Boss.State.DORMANT
	data.choir = boss.health
	data.guard = boss.guard_health()
	data.power = not level.get_node("Access/Power").enabled
	data.door = level.get_node("Access/Exit").unlocked
	data.complete = complete
	Armory.capture(level.get_node("Loadout"),data)
	return data

static func restore(level: Node, data: Dictionary) -> void:
	var player := level.get_node("Player")
	player.health = data.hp
	level.get_node("SectorCheckpoint" if data.awake else "EntryCheckpoint").place(player)
	Armory.restore(level.get_node("Loadout"),data)
	level.get_node("Choir").restore(data.choir,data.awake,data.guard)
	var archive := level.get_node("Archive")
	archive.include_all(data.arrival_log,data.gallery_log,data.ward_log,data.signal_log)
	archive.restore_records(data.log,data.power)
	level.get_node("Access").restore_progress(data.power,data.door)
