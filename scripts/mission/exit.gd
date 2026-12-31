extends Area3D

signal reached
var unlocked := false
var finished := false

func _ready() -> void:
	body_entered.connect(_cross)

func _cross(_body: Node3D) -> void:
	if not unlocked or finished:
		return
	finished = true
	set_deferred("monitoring",false)
	reached.emit()
