extends "res://scripts/mission/lower_radio.gd"

const GROUNDED := "05:58   /   Flight operations\n\nIce on the rotors. All aircraft grounded until 06:00. Dispatch sent a second copy of the rescue manifest. Both list the same responder."
const SUBJECT := "04:42   /   First successful transfer\n\nVolunteer signature matches your badge. The subject requested a familiar memory to wake up in. We supplied a rescue flight.\n\nVarga’s note — He asked for his ring back. Both of them did."

func include_vault(data: Dictionary) -> void:
	include_all(data.arrival_log,data.gallery_log,data.ward_log,data.signal_log)
	if data.lower_log:
		entries.append(ROLL)
	entries.append(VOICE)
	previous_count = entries.size()

func show_page(step: int) -> void:
	super.show_page(step)
	if index < previous_count and entries[index] in [ROLL,VOICE]:
		page.get_node("Title").text = "05   /   The roll call" if entries[index] == ROLL else "05   /   One voice"

func _configure() -> void:
	opening = preload("res://assets/audio/ring.wav")
	reply = preload("res://assets/audio/transfer.wav")
	log_title = "Grounded"
	audit_title = "Subject zero"
	log_text = GROUNDED
	audit_text = SUBJECT
	hint = "Read the flight log to the right of the racks."
	$Screen/Sign.text = "ARCHIVE   /   06\n\nFLIGHT LOG\n05:58"

func _subtitle(t: float) -> void:
	var line: Label = radio.get_node("Line")
	if voice.stream == opening:
		line.text = "You left your ring beside the scanner." if t < 4.35 else "I kept it for you. Do you remember why?"
	else:
		line.text = "Your scan was our first successful transfer." if t < 4.35 else "The rescue mission was your cover memory."
	radio.visible = t > 0.2
