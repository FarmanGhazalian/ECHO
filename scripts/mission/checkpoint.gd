extends Marker3D

signal reached
@export var milestones: Array[NodePath] = []

func _ready() -> void:
	for path in milestones:
		var point := get_node(path)
		point.used.connect(activate)

func activate() -> void:
	reached.emit()

func place(player: CharacterBody3D) -> void:
	player.global_transform = global_transform
	player.velocity = Vector3.ZERO
