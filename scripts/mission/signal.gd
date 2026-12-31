extends "res://scripts/session.gd"

func _ready() -> void:
	super._ready()
	if Campaign.active:
		$Loadout.collected.connect(_checkpoint)
		$Access.changed.connect(_checkpoint)
		$Pulse.destroyed.connect(_checkpoint)
		$Lance.destroyed.connect(_checkpoint)
	else:
		$Loadout/Pickup.enabled = false
		$Loadout/Pickup.used.emit()
		$Access.completed.connect(_home,CONNECT_DEFERRED)

func _unhandled_input(event: InputEvent) -> void:
	if $Access.decoding:
		$Access.handle_decoder(event)
		return
	super._unhandled_input(event)
