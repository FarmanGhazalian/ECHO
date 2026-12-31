extends Control

const Campaign = preload("res://scripts/save/campaign.gd")
const Endings = preload("res://scripts/ui/endings.gd")
var preview_ending := 0
const CYAN := Color("6fdcff")
const GOLD := Color("ffbe66")
var slot: Dictionary = {}
var phase := 0.0
var summary := false
var failure := ""
@onready var panel := $Panel

func _ready() -> void:
	var video := get_node_or_null("/root/DisplayOptions")
	if video:
		video.mode_changed.connect(_refresh_display)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if preview_ending:
		_epilogue(preview_ending,0)
	elif summary:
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
	label.add_theme_color_override("font_outline_color",Color("021022"))
	label.add_theme_constant_override("outline_size",5)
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
	$Art.texture = preload("res://assets/textures/arrival.png")
	_label("P  R  O  J  E  C  T",17,CYAN)
	_label("E C H O",82)
	var chapter: int = slot.get("chapter",1)
	_label(["01     A R R I V A L","02     THE FACILITY","03     CONTAINMENT","04     THE SIGNAL","05     THE LOWER SECTOR","06     LOST MEMORIES","07     THE CORE","08     ECHO"][chapter-1],17,GOLD)
	_label(Campaign.notice,15,GOLD)
	var resume := _button("Continue",_continue,not slot.is_empty())
	resume.disabled = slot.is_empty()
	if slot.get("complete",false):
		resume.text = "   Chapter %02d   •   Completed" % slot.get("chapter",1)
	_button("New Game",_new,slot.is_empty())
	_button("Survival Mode",_survival)
	_button("Controls",_controls)
	_button("Display",_display)
	_button("Credits",_credits)
	_button("Quit",get_tree().quit)

func _refresh_display() -> void:
	if panel.get_child_count() and panel.get_child(0) is Label and panel.get_child(0).text == "DISPLAY":
		_display()

func _display(selected := 0, saved := true) -> void:
	_clear()
	var video := get_node("/root/DisplayOptions")
	var size_px: Vector2i = video.SIZES[video.resolution]
	_label("DISPLAY",32,CYAN)
	_label("F11    Toggle fullscreen" if saved else "Could not save display settings.",17,GOLD)
	var titles := [
		"Fullscreen" if video.fullscreen else "Windowed",
		"Window size   %d × %d" % [size_px.x,size_px.y],
		"Cinematic" if video.cinematic else "Performance   /   80% 3D",
		"VSync   On" if video.vsync else "VSync   Off"]
	for i in titles.size():
		var button := _button(titles[i],_adjust.bind(i),i == selected)
		button.disabled = i == 1 and video.fullscreen
	_button("Back",_home)

func _adjust(index: int) -> void:
	var video := get_node("/root/DisplayOptions")
	match index:
		0: video.fullscreen = not video.fullscreen
		1: video.resolution = (video.resolution+1) % video.SIZES.size()
		2: video.cinematic = not video.cinematic
		3: video.vsync = not video.vsync
	_display(index,video.apply(true))

func _survival() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main/survival.tscn")

func _controls() -> void:
	_clear()
	_label("FIELD GUIDE",32,CYAN)
	_label("WASD      Move     /     Shift   Sprint\nMouse     Look\nE              Interact or collect\nJ               Evidence journal\n←   →        Browse records\nRMB         Hold to aim\nLMB         Fire while aiming\nF               Reload\n1 / 2 / 3     K9, rifle, shotgun\nR               Retry checkpoint\nEsc           Pause and save",19)
	_button("Back",_home,true)

func _credits() -> void:
	_clear()
	_label("PROJECT   ECHO",34)
	_label("CHAPTERS   01 – 08",16,CYAN)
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
	get_tree().change_scene_to_file([Campaign.FACILITY,Campaign.GALLERY,Campaign.CONTAINMENT,Campaign.SIGNAL_ROOF,Campaign.LOWER,Campaign.MEMORY,Campaign.CORE,Campaign.FINALE][data.version-1])

func _gallery() -> void:
	var last := Campaign.checkpoint
	_advance(Campaign.gallery_start(last.get("arrival_log",last.log)))

func _ward() -> void:
	_advance(Campaign.Ward.start(Campaign.checkpoint))

func _signal_roof() -> void:
	_advance(Campaign.Transmission.start(Campaign.checkpoint))

func _lower() -> void:
	_advance(Campaign.Lower.start(Campaign.checkpoint))

func _memory() -> void:
	_advance(Campaign.Memory.start(Campaign.checkpoint))

func _core() -> void:
	_advance(Campaign.Core.start(Campaign.checkpoint))

func _finale() -> void:
	_advance(Campaign.Finale.start(Campaign.checkpoint))

func _revisit() -> void:
	var data := Campaign.checkpoint.duplicate()
	data.ending = 0
	data.complete = false
	_advance(data)

func _epilogue(ending: int, unlocked: int) -> void:
	var index := ending-1
	$Art.texture = Endings.still(index)
	_label("08    /    E C H O       •       CAMPAIGN COMPLETE",16,CYAN)
	_label(Endings.RESULTS[index],38)
	_label(Endings.TITLES[index],19,GOLD)
	var story := _label(Endings.STORIES[index],19)
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not preview_ending:
		var count := 0
		for i in 3:
			if unlocked & (1 << i):
				count += 1
		_label("Endings discovered   %d / 3     %s" % [count,failure],15,CYAN)
		_button("Revisit decision",_revisit)
		_button("Replay Chapter 08",_finale)
	_button("Main Menu",_return_home,true)

func _advance(data: Dictionary) -> void:
	var last := Campaign.checkpoint
	if not Campaign.save(data):
		Campaign.checkpoint = last
		failure = "Could not save. Check storage and try again."
		_results()
		return
	_launch(data)

func _results() -> void:
	_clear()
	var data := Campaign.checkpoint
	if data.version == 8:
		_epilogue(data.ending,data.unlocked)
		return
	if data.version == 7:
		$Art.texture = preload("res://assets/textures/core.png")
		_label("07    /    THE CORE",18,CYAN)
		_label("Mission complete",39)
		_label("CITY LINK    •    ONLINE",16,GOLD)
		_label("Evidence recovered      %d / 2" % (1 + int(data.log)),20)
		_label("“Where do you think we go?”",20,CYAN)
		_label(failure,15,GOLD)
		_button("Chapter 08   •   ECHO",_finale,true)
		_button("Main Menu",_return_home)
		_button("Replay Chapter 07",_core)
		return
	if data.version == 6:
		$Art.texture = preload("res://scripts/mission/recall.gd").still(2)
		_label("06    /    LOST MEMORIES",18,CYAN)
		_label("Mission complete",39)
		_label("SUBJECT ZERO    •    IDENTIFIED",16,GOLD)
		_label("Evidence recovered      %d / 2" % (1 + int(data.log)),20)
		_label("“Both of them did.”",20,CYAN)
		_label(failure,15,GOLD)
		_button("Chapter 07   •   The Core",_core,true)
		_button("Main Menu",_return_home)
		_button("Replay Chapter 06",_memory)
		return
	if data.version == 5:
		$Art.texture = preload("res://assets/textures/lower.png")
		_label("05    /    THE LOWER SECTOR",18,CYAN)
		_label("Mission complete",39)
		_label("THE CHOIR    •    SILENCED",16,GOLD)
		_label("Evidence recovered      %d / 2" % (1 + int(data.log)),20)
		_label("“One voice remains.”",20,CYAN)
		_label(failure,15,GOLD)
		_button("Chapter 06   •   Lost Memories",_memory,true)
		_button("Main Menu",_return_home)
		_button("Replay Chapter 05",_lower)
		return
	if data.version == 4:
		$Art.texture = preload("res://assets/textures/signal.png")
		_label("04    /    THE SIGNAL",18,CYAN)
		_label("Mission complete",39)
		_label("SURFACE LINK    •    RESTORED",16,GOLD)
		_label("Evidence recovered      %d / 2" % (1 + int(data.log)),20)
		_label("Security units disabled      %d / 2" % (int(data.pulse == 0) + int(data.lance == 0)),20)
		_label("“That’s your voice, answering.”",20,CYAN)
		_label(failure,15,GOLD)
		_button("Chapter 05   •   The Lower Sector",_lower,true)
		_button("Main Menu",_return_home)
		_button("Replay Chapter 04",_signal_roof)
		return
	if data.version == 3:
		$Art.texture = preload("res://assets/textures/ward.png")
		_label("03    /    CONTAINMENT",18,CYAN)
		_label("Mission complete",39)
		_label("WARD SEALED    •    CALL TRACED",16,GOLD)
		_label("Evidence recovered      %d / 2" % (1 + int(data.log)),20)
		_label("Specimens killed      %d / 2" % (int(data.stalker == 0) + int(data.matron == 0)),20)
		_label("“Who taught them your name?”",20,CYAN)
		_label(failure,15,GOLD)
		_button("Chapter 04   •   The Signal",_signal_roof,true)
		_button("Main Menu",_return_home)
		_button("Replay Chapter 03",_ward)
		return
	if data.version == 2:
		$Art.texture = preload("res://assets/textures/gallery.png")
		_label("02    /    THE FACILITY",18,CYAN)
		_label("Mission complete",39)
		_label("CONTAINMENT LIFT     •     ONLINE",16,GOLD)
		_label("Evidence recovered      %d / 2" % (1 + int(data.log)),20)
		_label("Security units disabled      %d / 2" % (int(data.scout == 0) + int(data.robot == 0)),20)
		_label("“Your brother is still waiting.”",20,CYAN)
		_label(failure,15,GOLD)
		_button("Chapter 03   •   Containment",_ward,true)
		_button("Main Menu",_return_home)
		_button("Replay Chapter 02",_gallery)
		return
	_label("01    /    ARRIVAL",18,CYAN)
	_label("Mission complete",39)
	_label("SECTOR  09     •     ACCESS GRANTED",16,GOLD)
	_label("Evidence recovered      %d / 2" % (1 + int(data.log)),20)
	_label("S-09     /     " + ("Destroyed" if data.robot == 0 else "Evaded"),20)
	_label("“Welcome back, Doctor Varga.”",20,CYAN)

	_label(failure,15,GOLD)
	_button("Chapter 02   •   The Facility",_gallery,true)
	_button("Main Menu",_return_home)
	_button("Replay Chapter 01",_start)

func _return_home() -> void:
	if summary:
		get_tree().paused = false
		get_tree().change_scene_to_file(Campaign.MENU)
	else:
		_home()
