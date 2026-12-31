extends Node3D

signal completed
const Route = preload("res://scripts/mission/route.gd")
@export var route: Route = preload("res://data/missions/arrival.tres")
@export var door_material: Material
@export var wall_material: Material
@onready var power := $Power
@onready var reader := $Reader
@onready var objective: Label = $Display/Objective
@onready var prompt: Label = $Display/Prompt

func _ready() -> void:
	if door_material:
		$Door/Mesh.material_override = door_material
	if wall_material:
		$Panel/Mesh.material_override = wall_material
		$Left/Mesh.material_override = wall_material
		$Right/Mesh.material_override = wall_material
	$Power/Sign.text = route.terminal_label
	power.used.connect(_restore)
	reader.used.connect(_open)
	$Exit.reached.connect(_finish)
	$Display/Chapter.text = route.title.to_upper()
	power.prompt = route.terminal_prompt
	reader.prompt = route.door_prompt
	objective.text = route.initial_objective

func _physics_process(_delta: float) -> void:
	prompt.text = ""
	for point in [power, reader]:
		if point.available():
			prompt.text = "[E]   " + point.prompt
			return
	if power.enabled and reader.has_overlapping_bodies():
		prompt.text = route.locked_hint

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
	objective.text = route.powered_objective

func _open() -> void:
	$Reader/Sign.text = "OPEN"
	objective.text = route.open_objective
	$Exit.unlocked = true
	$Door.open(route.opening_seconds)

func _finish() -> void:
	objective.text = route.completion_text
	completed.emit()

func restore_progress(powered: bool, opened: bool) -> void:
	if powered:
		power.enabled = false
		_restore()
	if opened:
		reader.enabled = false
		$Reader/Sign.text = "OPEN"
		objective.text = route.open_objective
		$Exit.unlocked = true
		$Door.open(0)
