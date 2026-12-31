extends CharacterBody3D

@export var walk_speed := 3.2
@export var sprint_speed := 6.0
@export var acceleration := 20.0
@onready var pivot: Node3D = $Pivot
@onready var suit: Node3D = $Suit

func _physics_process(delta: float) -> void:
	hurt = maxf(0,hurt - delta)
	var axis := Input.get_vector("left", "right", "forward", "back")
	var direction := pivot.basis * Vector3(axis.x, 0, axis.y)
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var horizontal := Vector3(velocity.x, 0, velocity.z).move_toward(direction * speed, acceleration * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	if direction.length_squared() > 0.01:
		suit.rotation.y = lerp_angle(suit.rotation.y, atan2(-direction.x, -direction.z), 1.0 - exp(-14.0 * delta))

var health := 100

signal defeated
var hurt := 0.0

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(0,health - amount)
	hurt = 0.34
	if health == 0:
		defeated.emit()
