extends Node3D

const VARGA := preload("res://assets/audio/varga.wav")
const ECHO := preload("res://assets/audio/echo.wav")
const LOG := "03:17   /   Dr. Elena Varga\n\nI asked the copy what it remembered. It tapped the glass twice, the way my brother used to knock on my door. I never told anyone about that.\n\nI erased the interview. Eleven minutes later, the copy asked me why I was crying."
const AUDIT := "03:28   /   Security door 09\n\nBadge presented     •     Response team\nMemory signature   •     Dr. Elena Varga\nPrevious entry         •     03:17\n\nThe reader accepted your memories before it checked your badge."
@export var opening: AudioStream = VARGA
@export var reply: AudioStream = ECHO
@export var log_text := LOG
@export var audit_text := AUDIT
@export var log_title := "The knock"
@export var audit_title := "Eleven minutes"
@export var hint := "Find Dr. Varga’s archive on the left wall in the entry hall.\n\nRestore power in the next room to recover the door’s access history."
@onready var terminal := $Terminal
@onready var voice: AudioStreamPlayer = $Voice
@onready var radio := $Display/Radio
@onready var journal := $Display/Journal
@onready var page := $Display/Journal/Page
var entries: Array[String] = []
var previous_count := 0
var index := 0
var pending := false

func _ready() -> void:
	terminal.used.connect(_collect)
	$"../Access/Power".used.connect(_power)
	voice.finished.connect(_next)
	_play(opening)

func _play(clip: AudioStream) -> void:
	voice.stream = clip
	radio.get_node("Portrait").visible = clip == opening
	radio.get_node("Speaker").text = "DR. ELENA VARGA    /    RECORDED MESSAGE" if clip == opening else "ECHO    /    ACCESS CONTROL"
	voice.play()
	_subtitle(0.0)

func _next() -> void:
	radio.hide()
	if pending:
		pending = false
		_play(reply)

func _subtitle(t: float) -> void:
	var line: Label = radio.get_node("Line")
	if voice.stream == VARGA:
		line.text = "If you can hear me, you’re inside ECHO-9."
		if t >= 3.5:
			line.text = "Restore power." if t < 4.85 else "Then ask the door when you last came through."
	else:
		line.text = "Welcome back, Doctor Varga." if t < 2.65 else "Your last visit was eleven minutes ago."
	radio.visible = t > 0.2

func _process(_delta: float) -> void:
	if voice.playing:
		_subtitle(voice.get_playback_position())
	$Display/Hint.text = "[E]   " + terminal.prompt if terminal.available() else "[J]   Evidence     %d / 2" % (entries.size() - previous_count)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and terminal.available():
		get_viewport().set_input_as_handled()
		terminal.interact()

func _collect() -> void:
	entries.append(log_text)
	$Screen/Sign.text = "ARCHIVED\n\n[J]   EVIDENCE"
	index = entries.size() - 1
	set_open(true)

func _power() -> void:
	entries.append(audit_text)
	index = entries.size() - 1
	if voice.playing:
		pending = true
	else:
		_play(reply)

func set_open(value: bool) -> void:
	journal.visible = value
	$Display/Hint.visible = not value
	if value:
		radio.hide()
	get_tree().paused = value
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED
	if value:
		show_page(0)

func show_page(step: int) -> void:
	var count := entries.size()
	page.get_node("Keys").text = "[J]   Close" if count < 2 else "[←]  [→]   Change record          [J]   Close"
	if count == 0:
		page.get_node("Header").text = "EVIDENCE    /    NO RECORDS RECOVERED"
		page.get_node("Title").text = "A voice on the radio"
		page.get_node("Body").text = hint
		return
	index = posmod(index + step,count)
	page.get_node("Header").text = "EVIDENCE    /    %02d OF %02d     •     ECHO-9" % [index+1,count]
	page.get_node("Title").text = log_title if entries[index] == log_text else audit_title
	if index < previous_count:
		page.get_node("Title").text = "01   /   The knock" if entries[index] == LOG else "01   /   Eleven minutes"
	page.get_node("Body").text = entries[index]

func restore_records(found_log: bool, powered: bool) -> void:
	if found_log:
		terminal.enabled = false
		entries.append(log_text)
		$Screen/Sign.text = "ARCHIVED\n\n[J]   EVIDENCE"
	if powered:
		voice.stop()
		_power()
