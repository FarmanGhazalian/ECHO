extends RefCounted

const WEAPONS := [preload("res://data/weapons/k9.tres"),preload("res://data/weapons/rifle.tres"),preload("res://data/weapons/shotgun.tres")]

static func initialize(data: Dictionary) -> void:
	for i in WEAPONS.size():
		data["owned%d" % i] = i == 0
		data["rounds%d" % i] = WEAPONS[i].capacity
		data["reserve%d" % i] = WEAPONS[i].starting_reserve

static func valid(data: Dictionary, schema: Dictionary) -> bool:
	for key in schema:
		var value = data.get(key)
		if schema[key] is bool:
			if not value is bool:
				return false
		elif not (value is int or value is float) or int(value) != value:
			return false
		else:
			data[key] = int(value)
	if data.hp < 1 or data.hp > 100 or not data.owned0:
		return false
	if data.selected not in [0,1,2] or not data["owned%d" % data.selected]:
		return false
	for i in WEAPONS.size():
		var spec = WEAPONS[i]
		var rounds: int = data["rounds%d" % i]
		var reserve: int = data["reserve%d" % i]
		if rounds < 0 or rounds > spec.capacity or reserve < 0 or reserve > spec.starting_reserve + (spec.pickup_rounds if i == 0 and data.ammo else 0):
			return false
	return true

static func capture(gear: Node, data: Dictionary) -> void:
	data.selected = gear.selected
	data.ammo = not gear.ammo.enabled
	for i in WEAPONS.size():
		data["owned%d" % i] = gear.guns[i].get_parent() == gear.suit
		data["rounds%d" % i] = gear.guns[i].rounds
		data["reserve%d" % i] = gear.guns[i].reserve

static func restore(gear: Node, data: Dictionary) -> void:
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
