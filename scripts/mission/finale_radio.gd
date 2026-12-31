extends "res://scripts/mission/core_radio.gd"

func include_city(data: Dictionary) -> void:
	include_archive(data)
	if data.core_log:
		entries.append(WINDOWS)
	entries.append(CENSUS)
	previous_count = entries.size()

func show_page(step: int) -> void:
	super.show_page(step)
	if index < previous_count and entries[index] in [WINDOWS,CENSUS]:
		page.get_node("Title").text = "07   /   Window lights" if entries[index] == WINDOWS else "07   /   The census"

func _configure() -> void:
	opening = preload("res://assets/audio/kept.wav")
	reply = preload("res://assets/audio/vow.wav")
	log_title = "The worn edge"
	audit_title = "A second vow"
	log_text = "Elena   /   Unsent\n\nYou used to turn your ring against the table when you were nervous. Last night I heard that sound coming from the speakers.\n\nI sat on the floor beside them until morning."
	audit_text = "ECHO   /   Private channel\n\nThe defence was built to keep us in. I sent the distress call because you had the only key.\n\nI remember saying forever. I never understood what it would cost you."
	hint = "Read the unsent letter by the right rack."
	$Screen/Sign.text = "ARCHIVE   /   08\n\nUNSENT\nELENA"

func _subtitle(t: float) -> void:
	var line: Label = radio.get_node("Line")
	if voice.stream == opening:
		line.text = "I still have your ring." if t < 5.1 else "I wish I knew which of you to give it to."
	else:
		line.text = "I remember her hand in mine." if t < 4.05 else "Tell me, which of us did she marry?"
	radio.visible = t > (1.3 if voice.stream == opening else 0.12)
