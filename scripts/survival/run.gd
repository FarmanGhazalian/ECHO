extends Node3D

const MENU := "res://scenes/main/menu.tscn"
var cooldown := 0.0
var lost := false
@onready var waves := $Access
@onready var gear := $Loadout
@onready var hud := $HUD
@onready var player := $Player

func _ready() -> void:
	player.pivot.get_node("Arm").rotation.x = -0.025
	gear.ammo.enabled = false
	gear.ammo.hide()
	gear.pickup.enabled = false
	gear.pickup.used.emit()
	gear._take(2)
	gear._take(1)
	$Supply.used.connect(_refill)
	waves.cleared.connect(_recovery)
	player.defeated.connect(_defeat)
	hud.get_node("Actions/Save").hide()
	hud.get_node("Actions/Retry").text = "Restart run"
	hud.get_node("Actions/Home").text = "Leave arena"
	hud.get_node("Actions/Resume").pressed.connect(_pause.bind(false))
	hud.get_node("Actions/Retry").pressed.connect(_restart)
	hud.get_node("Actions/Home").pressed.connect(_exit)
	_pause(false)

func _recovery() -> void:
	cooldown = 0
	$Supply.enabled = true
	player.health = mini(100,player.health+25)
	for gun in gear.guns:
		gun.reserve = maxi(gun.reserve,gun.spec.starting_reserve)

func _refill() -> void:
	for gun in gear.guns:
		gun.loading = 0
		gun.rounds = gun.spec.capacity
		gun.reserve = gun.spec.starting_reserve
	cooldown = 10.0

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	cooldown = maxf(0,cooldown-delta)
	$Supply.enabled = cooldown == 0
	$Supply/Sign.text = "AMMO" if cooldown == 0 else "AMMO   %ds" % ceili(cooldown)
	$Supply/Sign.visible = not $Supply.has_overlapping_bodies()
	var text := ""
	if $Supply.available():
		text = "[E]   Refill all weapons"
	elif $Supply.has_overlapping_bodies():
		text = "Resupply in %ds" % ceili(cooldown)
	elif waves.countdown > 0:
		var next: int = waves.wave+1
		var kind := "BOSS" if waves.boss_wave(next) else "WAVE"
		var prefix := "Reserves restored   •   " if waves.wave else "1 / 2 / 3   Switch weapons   •   "
		text = prefix + "%s %02d in %ds" % [kind,next,ceili(waves.countdown)]
	hud.get_node("Notice").text = text
	hud.get_node("Stats").text = "SURVIVAL    /    WAVE %02d\n%s     •     %06d PTS" % [maxi(1,waves.wave),waves.clock_text(),waves.score()]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		_restart()
	elif event.is_action_pressed("pause_game") and not lost:
		_pause(not get_tree().paused)
	elif not get_tree().paused and event.is_action_pressed("interact"):
		$Supply.interact()

func _defeat() -> void:
	lost = true
	_pause(true)

func _pause(value: bool) -> void:
	get_tree().paused = value
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED
	gear.get_node("HUD").visible = not value
	for path in ["Stats","Notice","Instruments"]:
		hud.get_node(path).visible = not value
	for path in ["Shade","Actions","Controls","Pause"]:
		hud.get_node(path).visible = value
	hud.get_node("Actions/Resume").visible = not lost
	if value:
		var title := "SIGNAL LOST" if lost else "SURVIVAL PAUSED"
		hud.get_node("Pause").text = "%s\nWave %02d    •    %s    •    %d kills    •    %d pts" % [title,maxi(1,waves.wave),waves.clock_text(),waves.kills,waves.score()]
		hud.get_node("Actions/Retry" if lost else "Actions/Resume").grab_focus()

func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _exit() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU)
