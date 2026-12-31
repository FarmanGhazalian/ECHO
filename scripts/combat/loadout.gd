extends Node3D

@onready var pickup := $Pickup
@onready var status: Label = $HUD/Status
@onready var suit: Node3D = $"../Player/Suit"
var equipped := false

func _ready() -> void:
	pickup.used.connect(_equip)

func _physics_process(_delta: float) -> void:
	if equipped:
		return
	status.text = "[E]   " + pickup.prompt if pickup.available() else ""

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and pickup.available():
		get_viewport().set_input_as_handled()
		pickup.interact()

func _equip() -> void:
	equipped = true
	var model: Node3D = pickup.get_node("Model")
	model.reparent(suit, false)
	model.transform = Transform3D(Basis.IDENTITY, Vector3(0.345, 0.93, -0.1))
	pickup.hide()
	status.text = "K9   /   EQUIPPED"
