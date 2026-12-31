extends StaticBody3D

var health := 100

func take_damage(amount: int) -> void:
	health = maxi(0, health - amount)
	$Readout.text = "RANGE   /   %d" % health
	if health == 0:
		$Readout.text = "CLEARED"
		$Shape.set_deferred("disabled", true)
		$Plate.hide()
