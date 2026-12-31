extends RefCounted

# Each ring gives height, half-width, depth and optional fore/aft offset in cm.
const ATLAS = preload("res://assets/textures/responder.png")
const PACK = preload("res://assets/textures/sector.png")
enum Finish { FACE, FABRIC, PLATE, BACK, RUBBER, SKIN }
var materials := {}

func material(kind: int) -> StandardMaterial3D:
	if materials.has(kind):
		return materials[kind]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = PACK if kind == Finish.BACK else ATLAS
	mat.roughness = 0.44 if kind in [Finish.PLATE, Finish.BACK] else 0.83
	mat.metallic = 0.27 if kind == Finish.PLATE else 0.05
	if kind in [Finish.RUBBER, Finish.SKIN]:
		mat.albedo_texture = null
		mat.albedo_color = Color("995e43" if kind == Finish.SKIN else "202632")
	if kind == Finish.BACK:
		mat.emission_enabled = true
		mat.emission_texture = PACK
		mat.emission = Color.BLACK
		mat.emission_energy_multiplier = 0.28
	materials[kind] = mat
	return mat

func part(parent: Node3D, label: String, rows: Array, kind: int, offset := Vector3.ZERO) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var face := kind == Finish.FACE
	var segments := 32 if face else 12
	# Separate front and rear UV islands at the sides of the head and limbs.
	for half in 2:
		var base := half * (segments + 1) * rows.size()
		for j in rows.size():
			var row: Array = rows[j]
			var v := inverse_lerp(float(rows[-1][0]), float(rows[0][0]), float(row[0]))
			for i in range(segments + 1):
				var angle := PI * (float(i) / segments - 0.5 + half)
				var x := sin(angle)
				var z := cos(angle)
				var point := Vector3(x * row[1], row[0], z * row[2])
				if row.size() > 3:
					point.z += row[3]
				var uv := Vector2(0.5 + x * (0.48 if half == 0 else -0.48), v)
				var tile := Vector2.DOWN if kind == Finish.PLATE else Vector2.ONE
				if face:
					tile = Vector2(1 - half, 0)
					uv.x = 0.5 + (uv.x - 0.5) * 0.75
					uv.y = clampf((v - 0.13) * 1.14, 0.01, 0.99)
					if half == 0:
						uv.y = clampf(v * 1.26, 0.01, 0.99)
					if half == 1:
						# Project brow, nose bridge and tip beyond the cheek plane.
						var bridge := exp(-pow(x * 5.8, 2)) * exp(-pow((uv.y - 0.52) * 8, 2))
						point.z -= 2.4 * bridge
				st.set_uv(tile * 0.5 + Vector2.ONE * 0.003 + uv * 0.494)
				st.add_vertex(point * 0.01)
				if j > 0 and i > 0:
					var a := base + (j - 1) * (segments + 1) + i - 1
					for idx in [a, a + segments + 1, a + 1, a + 1, a + segments + 1, a + segments + 2]:
						st.add_index(idx)
	st.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.name = label
	mesh.mesh = st.commit()
	mesh.material_override = material(kind)
	parent.add_child(mesh)
	mesh.position = offset
	return mesh

func torso(root: Node3D) -> Node3D:
	part(root, "Pelvis", [[-11,10,7],[-5,17,12],[6,17,12],[10,14,9]], Finish.FABRIC)
	part(root, "Belt", [[3,16,12],[4,18,13],[11,18,13],[12,15,12]], Finish.FABRIC)
	part(root, "Vest", [[6,14,11],[18,16,12],[35,22,15],[45,23,14],[52,19,11],[56,8,8]], Finish.FABRIC)
	part(root, "Spine", [[15,8,2],[19,11,5],[39,16,6],[48,19,5],[51,14,3],[52,8,1]], Finish.BACK, Vector3(0,0,0.112))
	part(root, "Collar", [[49,12,10],[54,13,12],[59,12,10],[60,8,8]], Finish.FABRIC)
	part(root, "Neck", [[55,7,7],[61,6,7],[66,6,7]], Finish.SKIN)
	var head := part(root, "Head", [[0,1,1,-7],[1,4,4,-5],[4,7,8,-2],[8,8,10],[11,8.4,10.6],[12,8.5,10.6],[13,8.6,10.5],[14,8.7,10.5],[15,8.8,10.5],[17,9,10.8],[21,9.4,11.3],[24,8.6,10.6],[26,6,8],[27,3,4],[27.4,0,0]], Finish.FACE, Vector3(0,0.582,-0.025))
	for side in [-1,1]:
		part(head, "Ear", [[8,0.2,0.5],[9,1.1,1.4],[13,1.3,1.9],[14,0,0]], Finish.SKIN, Vector3(0.084 * side,0,0))
		part(root, "Pouch", [[-1,4,3],[1,5,5],[10,5,5],[12,4,4]], Finish.FABRIC, Vector3(0.168 * side,0,0.037))
	return head

func limb(root: Node3D, arm: bool) -> Array:
	var upper: MeshInstance3D
	var lower: MeshInstance3D
	var tip: MeshInstance3D
	if arm:
		upper = part(root,"UpperArm",[[-33,5,5],[-24,6,7],[-13,7,8],[0,7,8],[5,3,3]],Finish.FABRIC)
		part(upper,"Pauldron",[[-14,7,9],[-10,9,10.5],[0,9,11],[5,7,9],[8,3,4],[8.5,0,0]],Finish.PLATE)
		lower = part(root,"Forearm",[[-33,0,0],[-32,4,4],[-27,4.6,4.6],[-18,5,5],[-7,6,7],[0,6,6],[4,2,2]],Finish.FABRIC)
		part(lower,"Bracer",[[-24,5,5],[-21,5.6,5.6],[-9,6.6,7.4],[-6,6,6]],Finish.PLATE)
		tip = part(root,"Glove",[[-11,0,0],[-9,4,4],[-3,4.7,6],[4,4.8,4.8],[7,0,0]],Finish.FABRIC)
		for i in 4:
			part(tip,"Finger",[[-1,0,0],[0,1.2,3],[1.8,1.1,3],[2,0,0]],Finish.FABRIC,Vector3(0,-0.083+i*0.021,-0.036))
	else:
		upper = part(root,"Thigh",[[-44,6,7],[-34,8,9],[-18,10,11],[-6,10,12],[5,8,8]],Finish.FABRIC)
		part(upper,"Strap",[[-23,10,11],[-19,10.6,11.6]],Finish.RUBBER)
		lower = part(root,"Shin",[[-43,5,6],[-27,6,8],[-13,8,9],[0,7,8],[5,4,5]],Finish.FABRIC)
		part(lower,"Greave",[[-34,6.6,8],[-15,8.6,9.5],[0,8,9],[6,5,6]],Finish.PLATE)
		tip = part(root,"Boot",[[-9.1,0,0,-6],[-9,6,14,-6],[-7,7,15,-6],[-2,7,14,-6],[4,6,8],[12,6,7]],Finish.RUBBER)
	return [upper,lower,tip]
