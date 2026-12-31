extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for level in ["facility","gallery","containment","signal","lower","memory","core","finale","survival"]:
		var start := Time.get_ticks_msec()
		if change_scene_to_file("res://scenes/main/%s.tscn" % level) != OK:
			quit(1)
			return
		await scene_changed
		var loading := Time.get_ticks_msec() - start
		for i in 20:
			await process_frame
		start = Time.get_ticks_msec()
		for i in 90:
			await process_frame
		print("PROFILE %s load_ms=%d fps=%.1f draws=%d triangles=%d static_MB=%.1f" % [
			level,loading,90000.0/maxi(1,Time.get_ticks_msec()-start),
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
			OS.get_static_memory_usage()/1048576.0])
	quit()
