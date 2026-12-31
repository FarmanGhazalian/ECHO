extends "res://scripts/mission/archive.gd"

const Gallery = preload("res://scripts/mission/gallery_radio.gd")

func include_history(arrival: bool, gallery: bool) -> void:
	if arrival:
		entries.append(LOG)
	entries.append(AUDIT)
	if gallery:
		entries.append(Gallery.TICKET)
	entries.append(Gallery.REPORT)
	previous_count = entries.size()

func show_page(step: int) -> void:
	super.show_page(step)
	if index < previous_count:
		if entries[index] == Gallery.TICKET:
			page.get_node("Title").text = "02   /   Night shift"
		elif entries[index] == Gallery.REPORT:
			page.get_node("Title").text = "02   /   One light"

const NURSE := "02:51   /   Night nurse\n\nI turned off the intercom. Bed one kept singing the lullaby. Then bed two joined in. Same breath, same little cough in the middle.\n\nI checked the tape. The cough was mine."
const ISOLATION := "03:31   /   Isolation report\n\nBed 03 was decommissioned six years ago. Its microphone is still active.\n\nThe last call was routed through Communications. Someone on the surface picked up."

func _ready() -> void:
	_configure()
	super._ready()

func _configure() -> void:
	opening = preload("res://assets/audio/ward.wav")
	reply = preload("res://assets/audio/bed.wav")
	log_title = "Borrowed voices"
	audit_title = "The empty bed"
	log_text = NURSE
	audit_text = ISOLATION
	hint = "Read the nurse’s report on the right wall or seal the pressure circuit."
	$Screen/Sign.text = "ARCHIVE   /   03\n\nNIGHT NURSE\n02:51"


func _subtitle(t: float) -> void:
	var line: Label = radio.get_node("Line")
	if voice.stream == opening:
		line.text = "If you hear my brother, keep walking."
		if t >= 3.65:
			line.text = "Those things learned his voice" if t < 5.85 else "before they learned to breathe."
	else:
		line.text = "Bed three has been empty for six years."
		if t >= 4.4:
			line.text = "Doctor, who taught them your name?"
	radio.visible = t > 0.15
