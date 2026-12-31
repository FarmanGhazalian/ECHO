extends Control

const Campaign = preload("res://scripts/save/campaign.gd")
const CYAN := Color("6fdcff")
const GOLD := Color("ffbe66")
var slot: Dictionary = {}
var phase := 0.0
var summary := false
var failure := ""
@onready var panel := $Panel

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if summary:
		_results()
	else:
		get_tree().paused = false
		slot = Campaign.load_slot()
		_home()
	$Art.modulate = Color(0.44,0.54,0.65)
	create_tween().tween_property($Art,"modulate",Color.WHITE,1.15)

func _process(delta: float) -> void:
	phase += delta
	$Art.pivot_offset = size * 0.65
	$Art.scale = Vector2.ONE * (1.016 + 0.014 * sin(phase * 0.2))

func _clear() -> void:
	for child in panel.get_children():
		panel.remove_child(child)
		child.queue_free()

func _label(content: String, points: int, tint := Color.WHITE) -> Label:
	var label := Label.new()
	label.text = content
	label.add_theme_color_override("font_color",tint)
	label.add_theme_font_size_override("font_size",points)
	panel.add_child(label)
	return label

func _button(title: String, action: Callable, selected := false) -> Button:
	var button := Button.new()
	button.text = "   " + title
	button.name = title
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 46
	button.add_theme_font_size_override("font_size",20)
	for state in ["normal","focus","hover","pressed","disabled"]:
		var box := StyleBoxFlat.new()
		var hot: bool = state in ["focus","hover","pressed"]
		box.bg_color = Color("113850e6") if hot else Color("051322a8")
		box.border_width_left = 4
		box.border_color = CYAN if hot else Color("294154")
		button.add_theme_stylebox_override(state,box)
	button.pressed.connect(action)
	button.mouse_entered.connect(button.grab_focus)
	panel.add_child(button)
	if selected:
		button.grab_focus()
	return button

func _home() -> void:
	_clear()
	_label("P  R  O  J  E  C  T",17,CYAN)
	_label("E C H O",82)
	_label("01     A R R I V A L",17,GOLD)
	_label(Campaign.notice,15,GOLD)
	var resume := _button("Continue",_continue,not slot.is_empty())
	resume.disabled = slot.is_empty()
	if slot.get("complete",false):
		resume.text = "   Chapter 01   •   Completed"
	_button("New Game",_new,slot.is_empty())
	_button("Controls",_controls)
	_button("Credits",_credits)
	_button("Quit",get_tree().quit)

func _controls() -> void:
	_clear()
	_label("FIELD GUIDE",32,CYAN)
	_label("WASD      Move     /     Shift   Sprint\nMouse     Look\nE              Interact or collect\nJ               Evidence journal\n←   →        Browse records\nRMB         Hold to aim\nLMB         Fire while aiming\nF               Reload\nR               Retry checkpoint\nEsc           Pause and save",19)
	_button("Back",_home,true)

func _credits() -> void:
	_clear()
	_label("PROJECT   ECHO",34)
	_label("CHAPTER  01    /    ARRIVAL",16,CYAN)
	_label("Built with Godot 4.8\n\nOriginal environments and characters\ncreated for PROJECT ECHO.\n\nArtwork and textures   /   OpenAI\nDialogue voices   /   OpenAI Sound",18)
	_button("Back",_home,true)

func _new() -> void:
	if slot.is_empty():
		_start()
		return
	_clear()
	_label("Start over?",34)
	_label("This replaces the current checkpoint.",18,GOLD)
	_button("Keep progress",_home,true)
	_button("Start Chapter 01",_start)

func _start() -> void:
	var data := Campaign.DEFAULTS.duplicate()
	if not Campaign.save(data):
		Campaign.notice = "Save failed. Check free space and permissions."
		_home()
		return
	_launch(data)

func _continue() -> void:
	if slot.complete:
		Campaign.checkpoint = slot
		_results()
	else:
		_launch(slot)

func _launch(data: Dictionary) -> void:
	Campaign.active = true
	Campaign.checkpoint = data
	get_tree().paused = false
	get_tree().change_scene_to_file(Campaign.FACILITY)

func _results() -> void:
	_clear()
	var data := Campaign.checkpoint
	_label("01    /    ARRIVAL",18,CYAN)
	_label("Mission complete",39)
	_label("SECTOR  09     •     ACCESS GRANTED",16,GOLD)
	_label("Evidence recovered      %d / 2" % (1 + int(data.log)),20)
	_label("S-09     /     " + ("Destroyed" if data.robot == 0 else "Evaded"),20)
	_label("“Welcome back, Doctor Varga.”",20,CYAN)
	_label("02     THE FACILITY     /     Coming soon",16)
	_label(failure,15,GOLD)
	_button("Main Menu",_return_home,true)
	_button("Replay Chapter 01",_start)

func _return_home() -> void:
	if summary:
		get_tree().paused = false
		get_tree().change_scene_to_file(Campaign.MENU)
	else:
		_home()
