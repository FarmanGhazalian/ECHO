extends StaticBody3D

func take_damage(amount: int) -> void:
	get_parent().take_damage(amount*2)
