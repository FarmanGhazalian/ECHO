extends "res://scripts/session.gd"

func _ready() -> void:
	$ScoutSpawn.spawn()
	$Loadout/Target.queue_free()
	super._ready()
	if not Campaign.active:
		$Loadout/Pickup.enabled = false
		$Loadout/Pickup.used.emit()
		$Access.completed.connect(_home, CONNECT_DEFERRED)
