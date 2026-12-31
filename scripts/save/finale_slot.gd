extends RefCounted

const Armory = preload("res://scripts/save/armory_slot.gd")
const Boss = preload("res://scripts/ai/aegis.gd")

static func start(previous: Dictionary) -> Dictionary:
	var data := {"version":8, "chapter":8, "hp":100, "complete":false, "log":false,
		"arrival_log":previous.get("arrival_log",false), "gallery_log":previous.get("gallery_log",false),
		"ward_log":previous.get("ward_log",false), "signal_log":previous.get("signal_log",false),
		"lower_log":previous.get("lower_log",false), "memory_log":previous.get("memory_log",false),
		"core_log":previous.get("core_log",previous.get("log",false)),
		"ending":0, "unlocked":previous.get("unlocked",0),
		"power":false, "awake":false, "aegis":Boss.TOTAL, "guard":0,
		"selected":0, "ammo":false}
	Armory.initialize(data)
	for i in [1,2]:
		var initial := "issued%d" % i
		var owned := "owned%d" % i
		data[initial] = previous.get(initial if previous.get("version") == 8 else owned,false)
		data[owned] = data[initial]
	return data

static func validate(data: Dictionary) -> Dictionary:
	if not Armory.valid(data,start({})) or data.chapter != 8 or data.version != 8:
		return {}
	if (data.issued1 and not data.owned1) or (data.issued2 and not data.owned2):
		return {}
	if data.aegis < 0 or data.aegis > Boss.TOTAL:
		return {}
	if data.guard < 0 or data.guard > (75 if data.aegis > Boss.HALF else 100):
		return {}
	if data.aegis > Boss.MAX_HP and data.guard != 0:
		return {}
	if not data.awake and (data.aegis != Boss.TOTAL or data.guard != 0):
		return {}
	if (data.aegis == 0 and data.guard != 0) or (data.power and data.aegis != 0):
		return {}
	if data.ending < 0 or data.ending > 3 or data.unlocked < 0 or data.unlocked > 7:
		return {}
	if data.complete != (data.ending != 0):
		return {}
	if data.complete and (not data.power or (data.unlocked & (1 << (data.ending-1))) == 0):
		return {}
	return data

static func capture(level: Node, previous: Dictionary, complete: bool) -> Dictionary:
	var data := start(previous)
	var boss := level.get_node("Aegis")
	data.hp = level.get_node("Player").health
	data.log = not level.get_node("Archive").terminal.enabled
	data.awake = boss.state != Boss.State.DORMANT
	data.aegis = boss.health
	data.guard = boss.guard_health()
	data.power = not level.get_node("Access/Power").enabled
	if complete:
		data.ending = level.ending
		data.unlocked |= 1 << (level.ending-1)
	data.complete = complete
	Armory.capture(level.get_node("Loadout"),data)
	return data

static func restore(level: Node, data: Dictionary) -> void:
	var player := level.get_node("Player")
	player.health = data.hp
	level.get_node("SectorCheckpoint" if data.awake else "EntryCheckpoint").place(player)
	Armory.restore(level.get_node("Loadout"),data)
	level.get_node("Aegis").restore(data.aegis,data.awake,data.guard)
	var archive := level.get_node("Archive")
	archive.include_city(data)
	archive.restore_records(data.log,data.power)
	level.get_node("Access").restore_progress(data.power,false)
	if data.power:
		player.position = Vector3(0,0.05,-6.9)
