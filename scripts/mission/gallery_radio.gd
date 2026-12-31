extends "res://scripts/mission/archive.gd"

const TICKET := "03:19   /   Maintenance ticket 611\n\nVarga came down barefoot. She asked me to disconnect her brother’s room. I showed her the empty socket.\n\nWe stood there in the dark until the call button lit up again. She made me leave it on."
const REPORT := "03:22   /   Auxiliary load report\n\nExternal supply disconnected. One occupied room still drawing power.\n\nCall origin     •     Containment, bed 03\nRecipient      •     Your response headset\n\nYour team was still on the helicopter."

func _ready() -> void:
	opening = preload("res://assets/audio/lights.wav")
	reply = preload("res://assets/audio/promise.wav")
	log_title = "Night shift"
	audit_title = "One light"
	log_text = TICKET
	audit_text = REPORT
	hint = "Search the right bay for the night shift ticket.\n\nReconnect the cell to read the load report."
	$Screen/Sign.text = "ARCHIVE   /   02\n\nNIGHT SHIFT\n03:19"
	super._ready()

func include_arrival(found_log: bool) -> void:
	if found_log:
		entries.append(LOG)
	entries.append(AUDIT)
	previous_count = entries.size()

func _subtitle(t: float) -> void:
	var line: Label = radio.get_node("Line")
	if voice.stream == opening:
		line.text = "See those lights? Each one is a memory."
		if t >= 3.55:
			line.text = "I pulled the power cell." if t < 6.7 else "They kept blinking."
	else:
		line.text = "Doctor, you asked me to keep one light on."
		if t >= 4.5:
			line.text = "Your brother is still waiting at the door."
	radio.visible = t > 0.15
