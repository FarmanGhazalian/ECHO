extends Node3D

@onready var pickup := $Pickup
@onready var status: Label = $HUD/Status
@onready var suit = $"../Player/Suit"
var equipped := false
@onready var model := $Pickup/Model
@onready var pivot = $"../Player/Pivot"
@onready var camera: Camera3D = pivot.get_node("Arm/Camera")
@onready var ammo := $Ammo
var trigger := false

func _ready() -> void:
	pickup.used.connect(_equip)
	pickup.prompt = "Equip %s pistol" % model.spec.display_name
	ammo.prompt = "Take %d rounds" % model.spec.pickup_rounds
	$Pickup/Tag.text = "%s Pistol" % model.spec.display_name
	$Ammo/Tag.text = "%s Ammo" % model.spec.display_name

func _physics_process(_delta: float) -> void:
	if not equipped:
		pivot.shoulder(0.48)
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
			model.reserve += model.spec.pickup_rounds
			ammo.interact()
			ammo.hide()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") and pickup.available():
		get_viewport().set_input_as_handled()
		pickup.interact()

func _equip() -> void:
	equipped = true

	model.reparent(suit, false)
	suit.weapon = model
	model.fired.connect(suit.recoil)
	model.transform = Transform3D(Basis.IDENTITY, Vector3(0.345, 0.93, -0.1))
	pickup.hide()
	status.text = "%s equipped" % model.spec.display_name

func _update_weapon() -> void:
	var hp: int = $"../Player".health
	var aiming := Input.is_action_pressed("aim") and hp > 0
	pivot.shoulder(0.52 if aiming else 0.48)
	if aiming:
		suit.rotation.y = pivot.rotation.y
	camera.fov = lerpf(58.0,47.0,smoothstep(0.0,1.0,suit.raised))
	suit.aiming = aiming
	$HUD/Aim.visible = aiming
	if aiming and (trigger or (model.spec.automatic and Input.is_action_pressed("fire"))):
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
	status.text = "%s\n%s   %02d  |  %02d" % [hint, model.spec.display_name, model.rounds, model.reserve]
