extends SceneTree

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	for i in 45:
		await process_frame
	await RenderingServer.frame_post_draw
	quit(root.get_texture().get_image().save_png("res://.godot/preview.png"))
