extends "res://scripts/mission/archive.gd"

func _ready() -> void:
	opening = preload("res://assets/audio/air.wav")
	reply = preload("res://assets/audio/reply4.wav")
	log_title = "Line check"
	audit_title = "Return address"
	log_text = "Yesterday   /   Dispatch desk\n\nA responder called from ECHO-9 and asked us to turn the helicopter around. I heard rotor noise behind him.\n\nOur aircraft was still in the hangar. I kept the original tape."
	audit_text = "03:42   /   Project ECHO\n\nThe trial reconstructed a speaker from a memory scan. It learned to place calls without an operator.\n\nDispatch heard your voice on both ends. The return line terminates in the Lower Sector."
	hint = "Check the dispatch recording on the east deck."
	$Screen/Sign.text = "ARCHIVE   /   04\n\nDISPATCH\nLINE CHECK"
	super._ready()

func _subtitle(t: float) -> void:
	var line: Label = radio.get_node("Line")
	if voice.stream == opening:
		line.text = "I built ECHO to bring back a single memory."
		if t >= 4.25:
			line.text = "Last night, it called my mother." if t < 6.78 else "She thought it was me."
	else:
		line.text = "Your distress call reached the surface yesterday."
		if t >= 4.45:
			line.text = "Listen carefully. That’s your voice, answering."
	radio.visible = t > 0.15
