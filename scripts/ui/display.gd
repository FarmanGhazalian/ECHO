extends CanvasLayer

signal mode_changed

const SIZES := [Vector2i(960,540),Vector2i(1152,648),Vector2i(1280,720)]
var resolution := 1
var fullscreen := false
var cinematic := true
var vsync := true
var path := "user://display.cfg"

func _ready() -> void:
	get_window().title = "ECHO"
	process_mode = Node.PROCESS_MODE_ALWAYS
	if "--verify-campaign" in OS.get_cmdline_user_args():
		add_child(load("res://scripts/qa/campaign_run.gd").new())
	layer = -1
	var edges := ColorRect.new()
	edges.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edges.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var grade := ShaderMaterial.new()
	grade.shader = preload("res://assets/textures/edges.gdshader")
	edges.material = grade
	add_child(edges)
	if DisplayServer.get_name() == "headless":
		return
	if "--display-test" in OS.get_cmdline_user_args() or "--verify-campaign" in OS.get_cmdline_user_args():
		path = "user://display_test_%d.cfg" % OS.get_process_id()
	var cfg := ConfigFile.new()
	if cfg.load(path) == OK:
		for key in ["resolution","fullscreen","cinematic","vsync"]:
			var value = cfg.get_value("video",key,get(key))
			if typeof(value) == typeof(get(key)):
				set(key,value)
		resolution = clampi(resolution,0,SIZES.size()-1)
	apply()

func apply(save := false) -> bool:
	var window := get_window()
	window.mode = Window.MODE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED
	if not fullscreen:
		window.size = SIZES[resolution]
		window.move_to_center()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	visible = cinematic
	window.scaling_3d_scale = 1.0 if cinematic else 0.8
	if not save:
		return true
	var cfg := ConfigFile.new()
	for key in ["resolution","fullscreen","cinematic","vsync"]:
		cfg.set_value("video",key,get(key))
	return cfg.save(path) == OK

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		fullscreen = not fullscreen
		if not apply(true):
			push_warning("Could not save display settings.")
		mode_changed.emit()
		get_viewport().set_input_as_handled()
