extends "res://scripts/ai/sentinel.gd"

func protected_now() -> bool:
	return state == State.CHARGE and clock > charge_time - tracking_seconds

func take_damage(amount: int) -> void:
	if not protected_now():
		super.take_damage(amount)
