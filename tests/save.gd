extends SceneTree

const Save = preload("res://scripts/save/campaign.gd")
var failed := false

func check(ok: bool, label: String) -> void:
	print(label," ",ok)
	failed = failed or not ok

func _initialize() -> void:
	Save.path = "user://slot_test_%s.json" % OS.get_process_id()
	check(Save.load_slot().is_empty(),"missing")
	var data := Save.DEFAULTS.duplicate()
	check(Save.save(data),"first save")
	data.hp = 75
	check(Save.save(data) and Save.load_slot() == data,"round trip")
	data.hp = 50
	check(Save.save(data) and Save.load_slot().hp == 50,"rotate")
	var file := FileAccess.open(Save.path,FileAccess.WRITE)
	file.store_string("broken")
	file.close()
	check(Save.load_slot().hp == 75 and not Save.notice.is_empty(),"backup recovery")
	DirAccess.remove_absolute(Save.path + ".bak")
	check(Save.load_slot().is_empty() and not Save.notice.is_empty(),"corrupt save")
	file = FileAccess.open(Save.path,FileAccess.WRITE)
	file.store_string('{"version":1,"hp":0}')
	file.close()
	check(Save.load_slot().is_empty(),"reject invalid health")
	DirAccess.remove_absolute(Save.path)
	quit(int(failed))
