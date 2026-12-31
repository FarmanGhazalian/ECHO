extends "res://scripts/mission/core_art.gd"

func _stations() -> void:
	box(Vector3(5,0.49,9.4),Vector3(1.4,0.98,0.83),panel,false)
	label(Vector3(0,3.3,-8.74),"E C H O    /    INTERFACE",ICE,50)

func _reactor() -> void:
	box(Vector3(0,0.01,9),Vector3(16,0.015,0.1),amber,false)
	box(Vector3(-4.5,0.49,7),Vector3(1.25,0.98,0.86),panel,false)
	box(Vector3(-4.5,0.99,7),Vector3(1.2,0.04,0.78),amber,false)
	var violet := Color("a336ff")
	for s in [-1,1]:
		light(Vector3(3*s,3,-4),violet,8)
		for i in 5:
			var fin := box(Vector3(s*(3.8+i*0.9),3.6,-7.9),Vector3(0.14,8+i,0.16),strip(violet),false)
			fin.rotation.z = -s*0.25
