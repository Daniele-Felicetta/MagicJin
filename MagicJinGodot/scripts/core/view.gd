class_name View
extends RefCounted
# Campo visivo. Il gioco mostra sempre almeno 1920x1080 "pixel di gioco"; se la finestra o lo schermo e' piu' largo
# (schermo intero 21:9, ad esempio 3440x1440) si vede piu' mondo ai lati invece delle barre nere.
# Oltre il 21:9 (MAX_ASPECT) restano barre nere ai lati, per non regalare troppo vantaggio di vista.
# Camera, cielo, nebbia, interfaccia e post-produzione leggono View.size.

const BASE := Vector2(1920.0, 1080.0)
const MAX_ASPECT := 2.4

static var size := BASE      # dimensione del campo visivo in pixel di gioco
static var rev := 0          # cresce a ogni cambio: chi disegna in base alla dimensione lo ricontrolla
static var _last_win := Vector2i.ZERO

static func half() -> Vector2:
	return size * 0.5

# da chiamare all'avvio e a ogni cambio di dimensione della finestra
static func apply(win: Window) -> void:
	var ws := win.size
	if ws.x < 8 or ws.y < 8:
		return
	if ws == _last_win and rev > 0:
		return
	_last_win = ws
	var asp := float(ws.x) / float(ws.y)
	if asp > MAX_ASPECT:
		win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		win.content_scale_size = Vector2i(roundi(BASE.y * MAX_ASPECT), int(BASE.y))
	else:
		win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		win.content_scale_size = Vector2i(int(BASE.x), int(BASE.y))
	var ns := win.get_visible_rect().size
	if ns.x < 100.0 or ns.y < 100.0:
		ns = BASE
	if ns != size or rev == 0:
		size = ns
		rev += 1
