extends Resource

@export var display_name := "Sidearm"
@export_range(1, 100) var capacity := 8
@export_range(0, 500) var starting_reserve := 8
@export_range(1, 100) var pickup_rounds := 8
@export_range(1, 500) var damage := 25
@export_range(0.01, 10.0) var cooldown := 0.24
@export_range(0.1, 10.0) var reload_seconds := 1.2
@export_range(1.0, 200.0) var effective_range := 45.0
@export var automatic := false
@export var muzzle_distance := 0.32
@export var pitch := 1.0
@export_range(1,12) var pellets := 1
@export_range(0.0,0.25) var spread := 0.0
