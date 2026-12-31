extends "res://scripts/mission/access.gd"

@export var target: NodePath = ^"../Choir"
var restock := 0.0
@onready var boss := get_node(target)

func _ready() -> void:
	super._ready()
	boss.defeated.connect(_clear)
	$Supply.used.connect(_refill)
	$Supply/Sign.text = "AMMO"
	$Supply/Sign.font_size = 39
	$Power/Sign.hide()
	$Reader/Sign.hide()

func _clear() -> void:
	$Power/Sign.show()
	$Reader/Sign.show()
	objective.text = "Recover the voice at the left terminal."

func _refill() -> void:
	var gear := $"../Loadout"
	for gun in gear.guns:
		if gun.get_parent() == gear.suit:
			gun.loading = 0
			gun.rounds = gun.spec.capacity
			gun.reserve = maxi(gun.reserve,gun.spec.starting_reserve)
	restock = 8.0

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if boss.health > 0:
		prompt.text = ""
		if boss.state != boss.State.DORMANT:
			objective.text = "Shoot the red heart. Resupply on the left."
	if restock > 0:
		restock = maxf(0,restock-delta)
		$Supply/Sign.text = "AMMO   %ds" % ceili(restock)
		if restock == 0:
			$Supply.enabled = true
			$Supply/Sign.text = "AMMO"
	elif $Supply.available():
		prompt.text = "[E]   " + $Supply.prompt

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and $Supply.available():
		$Supply.interact()
		get_viewport().set_input_as_handled()
	elif boss.health == 0:
		super._unhandled_input(event)

func restore_progress(powered: bool, opened: bool) -> void:
	if boss.health == 0:
		_clear()
	super.restore_progress(powered,opened)
