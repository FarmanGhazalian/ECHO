extends "res://scripts/session.gd"

func _ready() -> void:
	super._ready()
	if Campaign.active:
		$Loadout.collected.connect(_checkpoint)
		$Access.changed.connect(_checkpoint)
		$Stalker.destroyed.connect(_checkpoint)
		$Matron.destroyed.connect(_checkpoint)
	else:
		$Loadout/Pickup.enabled = false
		$Loadout/Pickup.used.emit()
		$Access.completed.connect(_home,CONNECT_DEFERRED)
