extends "res://scripts/ai/sentinel.gd"

func take_damage(amount: int) -> void:
	var vulnerable := state in [State.CHARGE,State.RECOVER]
	super.take_damage(amount if vulnerable else maxi(1,amount >> 1))
