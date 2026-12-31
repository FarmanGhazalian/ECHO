extends AnimatableBody3D

@export var travel := Vector3(0,3.2,0)
@onready var opened_position := position + travel

func open(seconds: float) -> void:
	if seconds <= 0:
		position = opened_position
	else:
		create_tween().tween_property(self,"position",opened_position,seconds)
