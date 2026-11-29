class_name UiFont
extends RefCounted
# Caratteri di sistema (serif classici). Se uno manca viene usato il successivo dell'elenco.

static var _text: SystemFont = null
static var _bold: SystemFont = null
static var _title: SystemFont = null

static func _make(names: Array, weight: int = 400) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(names)
	f.font_weight = weight
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	f.hinting = TextServer.HINTING_NONE
	return f

static func text() -> Font:
	if _text == null:
		_text = _make(["Palatino Linotype", "Book Antiqua", "Georgia", "Times New Roman", "serif"])
	return _text

static func bold() -> Font:
	if _bold == null:
		_bold = _make(["Palatino Linotype", "Book Antiqua", "Georgia", "Times New Roman", "serif"], 700)
	return _bold

static func title() -> Font:
	if _title == null:
		_title = _make(["Old English Text MT", "Blackadder ITC", "Palatino Linotype", "Georgia", "serif"], 700)
	return _title
