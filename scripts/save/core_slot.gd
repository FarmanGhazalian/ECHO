extends RefCounted

const Armory = preload("res://scripts/save/armory_slot.gd")

const Link = preload("res://scripts/mission/coupler.gd")

static func start(previous: Dictionary) -> Dictionary:
	var data := {"version":7, "chapter":7, "hp":100, "complete":false, "log":false,
		"arrival_log":previous.get("arrival_log",false), "gallery_log":previous.get("gallery_log",false),
		"ward_log":previous.get("ward_log",false), "signal_log":previous.get("signal_log",false),
		"lower_log":previous.get("lower_log",false), "memory_log":previous.get("memory_log",previous.get("log",false)),
		"power":false, "door":false, "cells":Link.START, "rings":0, "bastion":150, "prism":180,
		"selected":0, "ammo":false}
	Armory.initialize(data)
	for i in [1,2]:
		var initial := "issued%d" % i
		var owned := "owned%d" % i
		data[initial] = previous.get(initial if previous.get("version") == 7 else owned,false)
		data[owned] = data[initial]
	return data

static func validate(data: Dictionary) -> Dictionary:
	if not Armory.valid(data,start({})) or data.chapter != 7 or data.version != 7:
		return {}
	if (data.issued1 and not data.owned1) or (data.issued2 and not data.owned2):
		return {}
	if data.bastion < 0 or data.bastion > 150 or data.prism < 0 or data.prism > 180:
		return {}
	if data.cells < 0 or data.cells > Link.FULL or data.rings < 0 or data.rings > 63:
		return {}
	if (data.cells != Link.FULL and data.rings != 0) or data.power != (data.rings == Link.TARGET):
		return {}
	if (data.door and not data.power) or (data.complete and not data.door):
		return {}
	return data

static func capture(level: Node, previous: Dictionary, complete: bool) -> Dictionary:
	var data := start(previous)
	data.hp = level.get_node("Player").health
	data.log = not level.get_node("Archive").terminal.enabled
	data.cells = level.get_node("Access").cells
	data.rings = level.get_node("Access").rings
	for unit in ["Bastion","Prism"]:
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
	level.get_node("SectorCheckpoint" if data.cells == Link.FULL else "EntryCheckpoint").place(player)
	Armory.restore(level.get_node("Loadout"),data)
	for unit in ["Bastion","Prism"]:
		var enemy := level.get_node(unit)
		enemy.health = data[unit.to_lower()]
		if enemy.health == 0:
			enemy.queue_free()
	level.get_node("Access").cells = data.cells
	level.get_node("Access").rings = data.rings
	level.get_node("Access").refresh()
	var archive := level.get_node("Archive")
	archive.include_archive(data)
	archive.restore_records(data.log,data.power)
	level.get_node("Access").restore_progress(data.power,data.door)
