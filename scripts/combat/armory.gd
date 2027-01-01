extends "res://scripts/combat/loadout.gd"

signal collected
const Gun = preload("res://scripts/combat/long_gun.gd")
var guns: Array[Node3D] = []
var racks: Array[Area3D] = []
var selected := 0

func _ready() -> void:
	super._ready()
	$Target.queue_free()
	ammo.global_position = Vector3(4,0.55,14)
	ammo.prompt = "Take K9 ammo"
	guns.append(model)
	add_rack(preload("res://data/weapons/rifle.tres"),Vector3(-2,1,12),"RIFLE")
	add_rack(preload("res://data/weapons/shotgun.tres"),Vector3(2,1,12),"SHOTGUN")

func add_rack(spec: Resource, at: Vector3, kind: String) -> void:
	var rack := preload("res://scenes/components/terminal.tscn").instantiate()
	add_child(rack)
	rack.global_position = at
	rack.prompt = "Take " + spec.display_name
	var sign := rack.get_node("Sign") as Label3D
	sign.position = Vector3(0,0.52,0)
	sign.font_size = 26
	sign.text = "[%d]   %s   %s" % [guns.size()+1,spec.display_name,kind]
	sign.modulate = Color("7eeaff")
	var gun := Gun.new()
	gun.spec = spec
	rack.add_child(gun)
	gun.rotation.y = PI/2
	racks.append(rack)
	rack.used.connect(_take.bind(guns.size()))
	guns.append(gun)

func _take(slot: int) -> void:
	var rack := racks[slot-1]
	rack.enabled = false
	rack.hide()
	var gun = guns[slot]
	gun.reparent(suit,false)
	gun.fired.connect(suit.recoil)
	_select(slot)
	collected.emit()

func _select(slot: int) -> void:
	if slot == selected or slot < 0 or slot >= guns.size() or guns[slot].get_parent() != suit:
		return
	model.loading = 0
	trigger = false
	model.hide()
	model = guns[slot]
	suit.weapon = model
	selected = slot
	model.show()

func _unhandled_input(event: InputEvent) -> void:
	if not equipped or $"../Player".health <= 0:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var slot: int = event.physical_keycode - KEY_1
		if slot >= 0 and slot < guns.size():
			_select(slot)
			return
	if event.is_action_pressed("interact"):
		for rack in racks:
			if rack.available():
				rack.interact()
				get_viewport().set_input_as_handled()
				return
	if ammo.available() and selected != 0 and event.is_action_pressed("interact"):
		guns[0].reserve += guns[0].spec.pickup_rounds
		ammo.interact()
		ammo.hide()
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)

func _update_weapon() -> void:
	super._update_weapon()
	for rack in racks:
		if rack.available():
			status.text = "[E]   " + rack.prompt
