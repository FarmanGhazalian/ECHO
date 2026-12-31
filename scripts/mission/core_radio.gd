extends "res://scripts/mission/memory_radio.gd"

const WINDOWS := "06:12   /   Night operator\n\nThe windows go dark one street at a time. I asked Varga if we were losing nodes. She told me to watch the eastern towers.\n\nAt dawn, somebody there opened the curtains."
const CENSUS := "06:21   /   ECHO internal census\n\nThe first streets came from your childhood. The other scans filled them with people. Every light is a mind still running.\n\nBurn the array and every record dies. Suspend it and the city waits. Join it and they can follow you out."

func include_archive(data: Dictionary) -> void:
	include_vault(data)
	if data.memory_log:
		entries.append(GROUNDED)
	entries.append(SUBJECT)
	previous_count = entries.size()

func show_page(step: int) -> void:
	super.show_page(step)
	if index < previous_count and entries[index] in [GROUNDED,SUBJECT]:
		page.get_node("Title").text = "06   /   Grounded" if entries[index] == GROUNDED else "06   /   Subject zero"

func _configure() -> void:
	opening = preload("res://assets/audio/city.wav")
	reply = preload("res://assets/audio/dream.wav")
	log_title = "Window lights"
	audit_title = "The census"
	log_text = WINDOWS
	audit_text = CENSUS
	hint = "Check the operator’s log by the right weapon rack."
	$Screen/Sign.text = "ARCHIVE   /   07\n\nNIGHT SHIFT\n06:12"

func _subtitle(t: float) -> void:
	var line: Label = radio.get_node("Line")
	if voice.stream == opening:
		line.text = "We thought the copies slept between tests." if t < 4.2 else "Then we found the city they’d built together."
	else:
		line.text = "You taught us how to dream." if t < 4.1 else "When you cut the power, where do you think we go?"
	radio.visible = t > 0.2
