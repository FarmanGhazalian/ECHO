extends Node3D

@export var sensitivity := 0.0025
@export var invert_y := false
@onready var arm: SpringArm3D = $Arm

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.screen_relative.x * sensitivity)
		var pitch: float = event.screen_relative.y * sensitivity * (1 if invert_y else -1)
		arm.rotation.x = clampf(arm.rotation.x + pitch, -1.1, 0.7)

func shoulder(distance: float) -> void:
	var origin := get_parent_node_3d().global_position + Vector3.UP * position.y
	var right := global_basis.x
	var query := PhysicsRayQueryParameters3D.create(origin, origin + right * (distance + 0.15), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit:
		distance = maxf(0.0, origin.distance_to(hit.position) - 0.15)
	global_position = origin + right * distance
