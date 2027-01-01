extends RefCounted

# A single mesh of tapered curved locks follows the skull in local metres.
static func build(head: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 842
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 294:
		var angle := i * 2.39996
		var front := smoothstep(-0.1,0.9,-cos(angle))
		var start := rng.randf_range(0.04,1.24-front*0.49)
		var stop := minf(start+rng.randf_range(0.42,0.87),2.04-front*0.58+0.15*cos(angle)+rng.randf_range(-0.13,0.1))
		var tint := Color(rng.randf_range(0.08,0.98),0,0)
		var width := rng.randf_range(0.003,0.012)
		var skew := rng.randf_range(-0.61,-0.08)
		var previous := PackedVector3Array()
		for j in 6:
			var t := j/5.0
			var a := angle + skew*t
			var b := lerpf(start,stop,t)
			var normal := Vector3(sin(a)*sin(b),cos(b),cos(a)*sin(b))
			var center := Vector3(0,0.183,0) + normal*Vector3(0.097,0.107,0.121)
			center += normal*(0.011*sin(t*PI)-0.004)
			var right := Vector3(cos(a),0,-sin(a))*width*(1.0-t*t)
			var row := PackedVector3Array([center-right,center+normal*0.004,center+right])
			if j:
				for k in 2:
					for point in [previous[k],row[k],previous[k+1],previous[k+1],row[k],row[k+1]]:
						st.set_color(tint)
						st.set_uv(Vector2(0.5+0.5*(point-center).dot(right.normalized())/width,t))
						st.set_normal((point-Vector3(0,0.183,0)).normalized().lerp(normal,0.42))
						st.add_vertex(point)
			previous = row
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/textures/locks.gdshader")
	var hair := MeshInstance3D.new()
	hair.mesh = st.commit()
	hair.material_override = mat
	head.add_child(hair)
