extends CanvasLayer

signal chosen(index: int)
signal cancelled

const TITLES := ["Destroy ECHO","Shut Down ECHO","Merge with ECHO"]
const COSTS := [
	"Burn the core. The city, the facility and every record will be lost.",
	"Suspend the city and escape. The system could wake again.",
	"Take the city into your mind. You may never be alone again."
]
const RESULTS := ["Ashes","The last window","One more voice"]
const STORIES := [
	"The mountain folds in on itself. Every light goes out. ECHO and its records are gone.\n\nElena presses the ring into your palm. For the first time in years, you hear only the wind.",
	"You cut the power and reach the helicopter. The city sleeps beneath the ice.\n\nAs the pilot lifts off, a window lights up. Two knocks sound in your headset. You answer with two of your own.",
	"You open the link. A thousand streets unfold behind your eyes. The city leaves the mountain with you.\n\nElena asks if you are still there. A thousand voices say yes. Yours is the last."
]
var pending := -1
var question: Label
var confirm := Button.new()
var cards: Array[Button] = []

static func still(index: int) -> AtlasTexture:
	var frame := AtlasTexture.new()
	frame.atlas = preload("res://assets/textures/endings.png")
	var h := floorf(frame.atlas.get_height()/3.0)
	frame.region = Rect2(0,h*index+5,frame.atlas.get_width(),h-10)
	return frame

func _label(y: int, words: String, points: int, tint: Color) -> Label:
	var caption := Label.new()
	caption.text = words
	caption.position = Vector2(0,y)
	caption.size.x = 1152
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size",points)
	caption.add_theme_color_override("font_color",tint)
	add_child(caption)
	return caption

func _ready() -> void:
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color("020916fa")
	bg.size = Vector2(1152,648)
	add_child(bg)
	_label(54,"08    /    E C H O",18,Color("7beaff"))
	_label(92,"Choose the city’s fate",36,Color.WHITE)
	_label(155,"“I remember her hand in mine. Tell me, which of us did she marry?”",19,Color("aacbe1"))
	for i in 3:
		var card := Button.new()
		card.name = TITLES[i]
		card.position = Vector2(39+i*364,215)
		card.size = Vector2(346,206)
		card.text = TITLES[i]
		card.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		card.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.expand_icon = true
		card.icon = still(i)
		card.add_theme_font_size_override("font_size",20)
		card.pressed.connect(_preview.bind(i))
		add_child(card)
		cards.append(card)
	question = _label(452,"Select an outcome to review its consequences.",20,Color("ffd080"))
	confirm.name = "Confirm"
	confirm.position = Vector2(406,504)
	confirm.size = Vector2(340,50)
	confirm.pressed.connect(_confirm)
	add_child(confirm)
	confirm.hide()
	var back := Button.new()
	back.name = "Return"
	back.text = "Return to the chamber"
	back.position = Vector2(441,572)
	back.size = Vector2(270,40)
	back.pressed.connect(cancelled.emit)
	add_child(back)
	cards[1].grab_focus()

func _preview(index: int) -> void:
	pending = index
	question.text = COSTS[index]
	confirm.text = "Confirm   /   "+TITLES[index]
	confirm.show()

func _confirm() -> void:
	if pending >= 0:
		chosen.emit(pending)
