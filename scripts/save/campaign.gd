extends RefCounted

const FACILITY := "res://scenes/main/facility.tscn"
const GALLERY := "res://scenes/main/gallery.tscn"
const CONTAINMENT := "res://scenes/main/containment.tscn"
const Ward = preload("res://scripts/save/ward_slot.gd")
const SIGNAL_ROOF := "res://scenes/main/signal.tscn"
const Transmission = preload("res://scripts/save/signal_slot.gd")
const LOWER := "res://scenes/main/lower.tscn"
const Lower = preload("res://scripts/save/lower_slot.gd")
const MEMORY := "res://scenes/main/memory.tscn"
const Memory = preload("res://scripts/save/memory_slot.gd")
const CORE := "res://scenes/main/core.tscn"
const Core = preload("res://scripts/save/core_slot.gd")
const FINALE := "res://scenes/main/finale.tscn"
const Finale = preload("res://scripts/save/finale_slot.gd")
const MENU := "res://scenes/main/menu.tscn"
const K9 = preload("res://data/weapons/k9.tres")
static var DEFAULTS := {"version":1, "hp":100, "k9":false, "rounds":K9.capacity, "reserve":K9.starting_reserve,
	"ammo":false, "log":false, "power":false, "door":false, "robot":125, "complete":false}
static func gallery_start(arrival_log: bool) -> Dictionary:
	var data := DEFAULTS.duplicate()
	data.merge({"version":2, "chapter":2, "k9":true, "arrival_log":arrival_log,
		"cell":false, "step":0, "scout":75}, true)
	return data

static var path := "user://arrival.json"
static var active := false
static var checkpoint: Dictionary = {}
static var notice := ""

static func read_slot(file_name: String) -> Dictionary:
	if not FileAccess.file_exists(file_name):
		return {}
	var parsed := JSON.new()
	if parsed.parse(FileAccess.get_file_as_string(file_name)) != OK or not parsed.data is Dictionary:
		return {}
	var data: Dictionary = parsed.data
	if data.get("version") == 8:
		return Finale.validate(data)
	if data.get("version") == 7:
		return Core.validate(data)
	if data.get("version") == 6:
		return Memory.validate(data)
	if data.get("version") == 5:
		return Lower.validate(data)
	if data.get("version") == 4:
		return Transmission.validate(data)
	if data.get("version") == 3:
		return Ward.validate(data)
	var gallery: bool = data.get("version") == 2
	if not gallery and (data.get("version") != 1 or data.has("chapter")):
		return {}
	var schema := gallery_start(false) if gallery else DEFAULTS
	for key in schema:
		if not data.has(key):
			if gallery:
				return {}
			data[key] = schema[key]
		if schema[key] is bool:
			if not data[key] is bool:
				return {}
		else:
			if not (data[key] is float or data[key] is int) or data[key] != int(data[key]):
				return {}
			data[key] = int(data[key])
	if data.hp < 1 or data.hp > 100 or data.robot < 0 or data.robot > 125:
		return {}
	if data.rounds < 0 or data.rounds > K9.capacity or data.reserve < 0 or data.reserve > K9.starting_reserve + K9.pickup_rounds:
		return {}
	if (data.door and not data.power) or (data.complete and not data.door):
		return {}
	if gallery:
		if data.chapter != 2 or not data.k9 or data.scout < 0 or data.scout > 75:
			return {}
		if data.step < 0 or data.step > 3 or (data.power and not data.cell):
			return {}
		if (data.step > 0 and not data.power) or (data.door and data.step != 3):
			return {}
	return data

static func load_slot() -> Dictionary:
	notice = ""
	var data := read_slot(path)
	if data.is_empty():
		data = read_slot(path + ".bak")
		if not data.is_empty():
			notice = "Recovered the previous checkpoint."
		elif FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak"):
			notice = "Save unreadable. Start a new game."
	return data

static func save(data: Dictionary) -> bool:
	# Keep an in-memory retry even if storage becomes unavailable.
	checkpoint = data.duplicate()
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp,FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	if read_slot(tmp) != data:
		return false
	if not read_slot(path).is_empty():
		if DirAccess.rename_absolute(path,path + ".bak") != OK:
			return false
	return DirAccess.rename_absolute(tmp,path) == OK

static func capture(level: Node, complete := false) -> Dictionary:
	if level.has_node("Aegis"):
		return Finale.capture(level,checkpoint,complete)
	if level.has_node("Access/Coupling"):
		return Core.capture(level,checkpoint,complete)
	if level.has_node("Access/Recall"):
		return Memory.capture(level,checkpoint,complete)
	if level.has_node("Choir"):
		return Lower.capture(level,checkpoint,complete)
	if level.has_node("Access/Decoder"):
		return Transmission.capture(level,checkpoint,complete)
	if level.has_node("Coolant"):
		return Ward.capture(level,checkpoint,complete)
	var gun := level.get_node("Loadout")
	var access := level.get_node("Access")
	var robot := level.get_node_or_null("Sentinel")
	var data := {"version":1, "hp":level.get_node("Player").health, "k9":gun.equipped,
		"rounds":gun.model.rounds, "reserve":gun.model.reserve, "ammo":not gun.ammo.enabled,
		"log":not level.get_node("Archive").terminal.enabled, "power":not access.power.enabled,
		"door":access.get_node("Exit").unlocked,
		"robot":robot.health if robot else 0, "complete":complete}
	if level.has_node("ScoutSpawn"):
		var scout := level.get_node_or_null("Scout")
		data.merge({"version":2, "chapter":2, "arrival_log":checkpoint.arrival_log,
			"cell":not access.get_node("Cell").enabled, "step":access.step,
			"scout":scout.health if scout else 0}, true)
	return data

static func restore(level: Node, data: Dictionary) -> void:
	if data.version == 8:
		Finale.restore(level,data)
		return
	if data.version == 7:
		Core.restore(level,data)
		return
	if data.version == 6:
		Memory.restore(level,data)
		return
	if data.version == 5:
		Lower.restore(level,data)
		return
	if data.version == 4:
		Transmission.restore(level,data)
		return
	if data.version == 3:
		Ward.restore(level,data)
		return
	var gun := level.get_node("Loadout")
	var player := level.get_node("Player")
	var bot := level.get_node("Sentinel")
	player.health = data.hp
	if data.k9:
		gun.pickup.enabled = false
		gun.pickup.used.emit()
		gun.model.rounds = data.rounds
		gun.model.reserve = data.reserve
	if data.ammo:
		gun.ammo.enabled = false
		gun.ammo.hide()
	if data.robot == 0:
		bot.queue_free()
	else:
		bot.health = data.robot
	if data.version == 2:
		level.get_node("Archive").include_arrival(data.arrival_log)
		var scout := level.get_node("Scout")
		if data.scout == 0:
			scout.queue_free()
		else:
			scout.health = data.scout
		level.get_node("SectorCheckpoint" if data.power else "EntryCheckpoint").place(player)
		level.get_node("Access").restore_lock(data.cell,data.power,data.step)
	elif data.robot == 0:
		level.get_node("SectorCheckpoint").place(player)
	elif data != DEFAULTS:
		level.get_node("EntryCheckpoint").place(player)
	level.get_node("Archive").restore_records(data.log,data.power)
	level.get_node("Access").restore_progress(data.power,data.door)
