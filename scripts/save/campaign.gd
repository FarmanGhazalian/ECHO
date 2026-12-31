extends RefCounted

const FACILITY := "res://scenes/main/facility.tscn"
const MENU := "res://scenes/main/menu.tscn"
const K9 = preload("res://data/weapons/k9.tres")
static var DEFAULTS := {"version":1, "hp":100, "k9":false, "rounds":K9.capacity, "reserve":K9.starting_reserve,
	"ammo":false, "log":false, "power":false, "door":false, "robot":125, "complete":false}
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
	if data.get("version") != 1:
		return {}
	for key in DEFAULTS:
		if not data.has(key):
			data[key] = DEFAULTS[key]
		if DEFAULTS[key] is bool:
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
	var gun := level.get_node("Loadout")
	var access := level.get_node("Access")
	var robot := level.get_node_or_null("Sentinel")
	return {"version":1, "hp":level.get_node("Player").health, "k9":gun.equipped,
		"rounds":gun.model.rounds, "reserve":gun.model.reserve, "ammo":not gun.ammo.enabled,
		"log":not level.get_node("Archive").terminal.enabled, "power":not access.power.enabled,
		"door":not access.power.enabled and not access.reader.enabled,
		"robot":robot.health if robot else 0, "complete":complete}

static func restore(level: Node, data: Dictionary) -> void:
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
		level.get_node("SectorCheckpoint").place(player)
	else:
		bot.health = data.robot
		if data != DEFAULTS:
			level.get_node("EntryCheckpoint").place(player)
	level.get_node("Archive").restore_records(data.log,data.power)
	level.get_node("Access").restore_progress(data.power,data.door)
