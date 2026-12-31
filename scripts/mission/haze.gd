extends RefCounted

static func attach(lamp: OmniLight3D) -> void:
	var options := lamp.get_node_or_null("/root/DisplayOptions")
	if options and not options.cinematic:
		return
	var plane := QuadMesh.new()
	plane.size = Vector2(5.6,3.7)
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://assets/textures/haze.gdshader")
	glow.set_shader_parameter("tint",lamp.light_color)
	plane.material = glow
	var mist := MeshInstance3D.new()
	mist.mesh = plane
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp.add_child(mist)
