extends Node3D

signal completed
@onready var power := $Power
@onready var reader := $Reader
@onready var objective: Label = $Display/Objective
@onready var prompt: Label = $Display/Prompt

func _ready() -> void:
	power.used.connect(_restore)
	reader.used.connect(_open)
	$Exit.body_entered.connect(_finish)
	objective.text = "Restore power at the left console."

func _physics_process(_delta: float) -> void:
	prompt.text = ""
	for point in [power, reader]:
		if point.available():
			prompt.text = "[E]   " + point.prompt
			return
	if power.enabled and reader.has_overlapping_bodies():
		prompt.text = "Locked   /   Power offline"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		for point in [power, reader]:
			if point.available():
				point.interact()
				prompt.text = ""
				get_viewport().set_input_as_handled()
				return

func _restore() -> void:
	$Power/Sign.text = "ONLINE"
	reader.enabled = true
	$Reader/Sign.text = "READY"
	objective.text = "Power restored. Open the security door."

func _open() -> void:
	$Reader/Sign.text = "OPEN"
	objective.text = "Cross the security threshold."
	create_tween().tween_property($Door, "position:y", 5.2, 0.8)

func _finish(_body: Node3D) -> void:
	if power.enabled or reader.enabled or not $Exit.monitoring:
		return
	$Exit.set_deferred("monitoring", false)
	objective.text = "ACCESS COMPLETE   /   Sector 09 reached. Press R to replay."
	completed.emit()

func restore_progress(powered: bool, opened: bool) -> void:
	if powered:
		power.enabled = false
		_restore()
	if opened:
		reader.enabled = false
		$Reader/Sign.text = "OPEN"
		objective.text = "Cross the security threshold."
		$Door.position.y = 5.2
