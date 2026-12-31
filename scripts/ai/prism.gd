extends "res://scripts/ai/sentinel.gd"

var repeat_delay := 0.0

func _physics_process(delta: float) -> void:
	var firing := state == State.CHARGE
	super._physics_process(delta)
	if state == State.DEAD or player.health <= 0:
		return
	if firing and state == State.RECOVER:
		repeat_delay = 0.68
	elif repeat_delay > 0:
		repeat_delay = maxf(0,repeat_delay-delta)
		if repeat_delay == 0:
			chassis.blast()
			var target: Vector3 = player.global_position + Vector3.UP*1.12
			if exposed and target.distance_to(lock) < 0.84:
				player.take_damage(damage)
