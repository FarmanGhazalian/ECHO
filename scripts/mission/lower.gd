extends "res://scripts/session.gd"

func _ready() -> void:
	super._ready()
	$Player/Pivot/Arm.rotation.x = 0
	if Campaign.active:
		$Loadout.collected.connect(_checkpoint)
		$Choir.milestone.connect(_checkpoint)
		$Choir.defeated.connect(_checkpoint)
	else:
		$Loadout/Pickup.enabled = false
		$Loadout/Pickup.used.emit()
		$Access.completed.connect(_home,CONNECT_DEFERRED)
