extends Node3D

@onready var pickup := $Pickup
@onready var status: Label = $HUD/Status
@onready var suit: Node3D = $"../Player/Suit"
var equipped := false
@onready var model := $Pickup/Model
@onready var pivot: Node3D = $"../Player/Pivot"
@onready var camera: Camera3D = pivot.get_node("Arm/Camera")
@onready var ammo := $Ammo
var trigger := false

func _ready() -> void:
	pickup.used.connect(_equip)

func _physics_process(_delta: float) -> void:
	if equipped:
		_update_weapon()
		return
	status.text = "[E]   " + pickup.prompt if pickup.available() else ""

func _unhandled_input(event: InputEvent) -> void:
	if equipped and $"../Player".health > 0:
		if event.is_action_pressed("reload"):
			model.reload()
		if event.is_action_pressed("fire"):
			trigger = true
		if event.is_action_pressed("interact") and ammo.available():
			ammo.interact()
			model.reserve += 8
			ammo.hide()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") and pickup.available():
		get_viewport().set_input_as_handled()
		pickup.interact()

func _equip() -> void:
	equipped = true

	model.reparent(suit, false)
	model.transform = Transform3D(Basis.IDENTITY, Vector3(0.345, 0.93, -0.1))
	pickup.hide()
	status.text = "K9   /   EQUIPPED"

func _update_weapon() -> void:
	var hp: int = $"../Player".health
	var aiming := Input.is_action_pressed("aim") and hp > 0
	pivot.position.x = 0.0
	pivot.position.z = 0.0
	if aiming:
		pivot.position += pivot.basis.x * 0.52
		suit.rotation.y = pivot.rotation.y
	camera.fov = 54 if aiming else 75
	suit.get_node("Arm9").rotation.x = 1.46 if aiming else 0.0
	suit.get_node("Glove2").position = Vector3(0.345,1.16,-0.34) if aiming else Vector3(0.345,0.875,0)
	model.position = Vector3(0.345,1.3,-0.4) if aiming else Vector3(0.345,0.93,-0.1)
	$HUD/Aim.visible = aiming
	if aiming and trigger:
		model.fire(camera)
	trigger = false
	$HUD/Aim.text = "×" if model.hit_time > 0 else ("✦" if model.wait > 0.16 else "+")
	var hint := ""
	if ammo.available():
		hint = "[E]   " + ammo.prompt
	elif model.loading > 0:
		hint = "RELOADING"
	elif model.rounds == 0:
		hint = "F   RELOAD" if model.reserve else "EMPTY"
	status.text = "%s   HP %d    K9   %02d / %02d" % [hint, hp, model.rounds, model.reserve]
