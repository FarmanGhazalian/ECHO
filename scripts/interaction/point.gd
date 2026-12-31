extends Area3D

signal used
@export var prompt := ""
@export var enabled := true

func available() -> bool:
	return enabled and has_overlapping_bodies()

func interact() -> void:
	if available():
		enabled = false
		used.emit()
