extends "res://scripts/session.gd"

func _ready() -> void:
	$ScoutSpawn.spawn()
	var target := $Loadout/Target
	$Loadout.remove_child(target)
	target.queue_free()
	super._ready()
	if Campaign.active:
		$Scout.destroyed.connect(_checkpoint)
		$Access.sequence_changed.connect(_checkpoint)
	else:
		$Loadout/Pickup.enabled = false
		$Loadout/Pickup.used.emit()
		$Access.completed.connect(_home, CONNECT_DEFERRED)
