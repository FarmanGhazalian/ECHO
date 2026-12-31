extends Node3D

@export var sensitivity := 0.0025
@export var invert_y := false
@onready var arm: SpringArm3D = $Arm

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.screen_relative.x * sensitivity)
		var pitch: float = event.screen_relative.y * sensitivity * (1 if invert_y else -1)
		arm.rotation.x = clampf(arm.rotation.x + pitch, -1.1, 0.7)
