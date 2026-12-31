extends SceneTree

func _initialize() -> void:
	var file := FileAccess.open("res://dist/THIRD-PARTY-NOTICES.txt",FileAccess.WRITE)
	if not file:
		quit(1)
		return
	file.store_line(Engine.get_license_text())
	for part in Engine.get_copyright_info():
		file.store_line("\n"+part.name)
		for info in part.parts:
			file.store_line("\n".join(info.copyright))
			file.store_line(info.license)
	var licenses := Engine.get_license_info()
	for key in licenses:
		file.store_line("\n"+key+"\n"+licenses[key])
	file.close()
	quit()
