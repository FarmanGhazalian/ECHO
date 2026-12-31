extends "res://scripts/mission/vault.gd"

signal decide

func _clear() -> void:
	super._clear()
	objective.text = "Listen to ECHO at the left terminal."

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if boss.health > 0 and boss.state != boss.State.DORMANT:
		objective.text = "Break the glowing core. Ammo on the left."

func _open() -> void:
	reader.enabled = true
	decide.emit()
