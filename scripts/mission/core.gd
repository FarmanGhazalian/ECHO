extends "res://scripts/session.gd"

func _ready() -> void:
	super._ready()
	$Player/Pivot/Arm.rotation.x = 0.035
	if Campaign.active:
		$Loadout.collected.connect(_checkpoint)
		$Access.changed.connect(_checkpoint)
		$Bastion.destroyed.connect(_checkpoint)
		$Prism.destroyed.connect(_checkpoint)
	else:
		$Loadout/Pickup.enabled = false
		$Loadout/Pickup.used.emit()
		$Access.completed.connect(_home,CONNECT_DEFERRED)

func _unhandled_input(event: InputEvent) -> void:
	if $Access.viewing:
		$Access.handle_panel(event)
		return
	super._unhandled_input(event)
