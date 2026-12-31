extends "res://scripts/mission/signal_radio.gd"

const ROLL := "02:06   /   Vault engineer\n\nI read the names aloud as we disconnected each patient. At the end I had one blank line.\n\nA voice from the empty bed said, ‘You missed me.’ Then it read my name."
const VOICE := "03:54   /   Residual channel\n\nThe Choir has fallen silent. A single memory remains on the return line.\n\nThe recording starts with the sound of a helicopter. Someone is teaching you what to say before you land."

func include_all(arrival: bool, gallery: bool, ward: bool, dispatch: bool) -> void:
	include_prior(arrival,gallery,ward)
	if dispatch:
		entries.append(DISPATCH)
	entries.append(RETURN_LINE)
	previous_count = entries.size()

func show_page(step: int) -> void:
	super.show_page(step)
	if index < previous_count:
		if entries[index] == DISPATCH:
			page.get_node("Title").text = "04   /   Line check"
		elif entries[index] == RETURN_LINE:
			page.get_node("Title").text = "04   /   Return address"

func _configure() -> void:
	opening = preload("res://assets/audio/deep.wav")
	reply = preload("res://assets/audio/choir.wav")
	log_title = "The roll call"
	audit_title = "One voice"
	log_text = ROLL
	audit_text = VOICE
	hint = "Read the engineer’s transcript to the right of the armoury."
	$Screen/Sign.text = "ARCHIVE   /   05\n\nROLL CALL\n02:06"

func _subtitle(t: float) -> void:
	var line: Label = radio.get_node("Line")
	if voice.stream == opening:
		line.text = "We put the memories we couldn’t separate down here."
		if t >= 4.35:
			line.text = "When one of them screams, they all do."
	else:
		line.text = "The chamber is quiet now. One voice remains."
		if t >= 4.48:
			line.text = "It has asked me to let you remember."
	radio.visible = t > 0.15
