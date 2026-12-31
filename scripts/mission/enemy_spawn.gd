extends Marker3D

@export var enemy: PackedScene = preload("res://scenes/enemies/sentinel.tscn")
@export_range(1.0, 50.0) var detection_range := 8.0

func spawn() -> CharacterBody3D:
	var unit := enemy.instantiate() as CharacterBody3D
	unit.transform = transform
	unit.detection_range = detection_range
	get_parent().add_child(unit)
	return unit
