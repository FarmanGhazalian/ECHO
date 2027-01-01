extends Resource

@export var title := ""
@export var initial_objective := ""
@export var powered_objective := ""
@export var open_objective := ""
@export var completion_text := ""
@export var terminal_label := "POWER"
@export var terminal_prompt := "Restore power"
@export var door_prompt := "Open security door"
@export var locked_hint := "Locked. Restore power first."
@export_range(0.1, 5.0) var opening_seconds := 0.8
# Leave blank when the campaign session owns the results screen.
@export_file("*.tscn") var destination := ""
