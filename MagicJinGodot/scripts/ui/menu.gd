class_name Menu
extends RefCounted
# Menu a voci verticali: azioni, interruttori, scelte e cursori. Si usa con tastiera, mouse e gamepad.
# Il disegno sta in MenuDraw, le pagine (titolo, pausa, impostazioni...) in MenuPages.

var title := ""
var sub := ""                       # frase sotto il titolo (ad esempio la domanda di conferma)
var lines: Array = []               # righe informative sopra le voci (pagina dei comandi)
var items: Array = []
var sel := 0
var row_h := 62.0
var width := 760.0
var wide := false                   # impostazioni: etichetta a sinistra, valore a destra
var foot := ""                      # barra dei tasti in fondo (vuota: quella solita)
var back_cb := Callable()
var _mouse_last := Vector2(-1.0, -1.0)
var _hold := 0.0
var _rep := 0.0
var _drag := -1
var _x := 0.0
var _ys := PackedFloat32Array()

func add_act(text: String, cb: Callable, hint: String = "") -> void:
	items.append({"k": "act", "t": text, "cb": cb, "h": hint})

func add_tog(text: String, get_cb: Callable, set_cb: Callable, hint: String = "") -> void:
	items.append({"k": "tog", "t": text, "get": get_cb, "set": set_cb, "h": hint})

func add_opt(text: String, opts: Array, get_cb: Callable, set_cb: Callable, hint: String = "") -> void:
	items.append({"k": "opt", "t": text, "o": opts, "get": get_cb, "set": set_cb, "h": hint})

func add_sld(text: String, lo: float, hi: float, step: float, get_cb: Callable, set_cb: Callable, hint: String = "") -> void:
	items.append({"k": "sld", "t": text, "lo": lo, "hi": hi, "st": step, "get": get_cb, "set": set_cb, "h": hint})

func add_gap() -> void:
	items.append({"k": "gap"})

# potenziamento del Santuario: nome, gradini presi e prezzo (disegnati da SantuarioPage)
func add_buy(text: String, id: String, cb: Callable, hint: String = "") -> void:
	items.append({"k": "buy", "t": text, "id": id, "cb": cb, "h": hint})

func reset(first: int = 0) -> void:
	sel = first
	_drag = -1
	_hold = 0.0
	_mouse_last = Vector2(-1.0, -1.0)
	if sel >= items.size() or items[sel]["k"] == "gap":
		sel = _step(sel, 1)

# ---------- geometria ----------
func arrange(view: Vector2, top_y: float) -> void:
	_x = (view.x - width) * 0.5
	_ys.resize(items.size() + 1)
	var y := top_y
	for i in items.size():
		_ys[i] = y
		y += row_h * (0.4 if items[i]["k"] == "gap" else 1.0)
	_ys[items.size()] = y

func total_h() -> float:
	var h := 0.0
	for it in items:
		h += row_h * (0.4 if it["k"] == "gap" else 1.0)
	return h

func end_y() -> float:
	return _ys[items.size()] if _ys.size() > items.size() else 0.0

func row_rect(i: int) -> Rect2:
	return Rect2(_x, _ys[i], width, _ys[i + 1] - _ys[i])

func track_rect(i: int) -> Rect2:
	var r := row_rect(i)
	return Rect2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y * 0.5 - 8.0, r.size.x * 0.36, 16.0)

# ---------- valori ----------
func opt_index(it: Dictionary) -> int:
	return clampi(int(it["get"].call()), 0, (it["o"] as Array).size() - 1)

func slider_frac(it: Dictionary) -> float:
	return clampf((float(it["get"].call()) - float(it["lo"])) / (float(it["hi"]) - float(it["lo"])), 0.0, 1.0)

func value_text(i: int) -> String:
	var it: Dictionary = items[i]
	match it["k"]:
		"tog":
			return "Sì" if bool(it["get"].call()) else "No"
		"opt":
			return String((it["o"] as Array)[opt_index(it)])
		"sld":
			return "%d%%" % roundi(float(it["get"].call()) * 100.0)
	return ""

func _step(from: int, d: int) -> int:
	var n := items.size()
	if n == 0:
		return 0
	var i := from
	for k in n:
		i = posmod(i + d, n)
		if items[i]["k"] != "gap":
			return i
	return from

func _change(i: int, d: int) -> void:
	var it: Dictionary = items[i]
	match it["k"]:
		"tog":
			it["set"].call(not bool(it["get"].call()))
		"opt":
			it["set"].call(posmod(opt_index(it) + d, (it["o"] as Array).size()))
		"sld":
			var v := float(it["get"].call()) + float(d) * float(it["st"])
			it["set"].call(snappedf(clampf(v, float(it["lo"]), float(it["hi"])), float(it["st"])))
		_:
			return
	Sfx.play("ui_move", 0.7, 1.15)

func _set_from_mouse(i: int, mx: float) -> void:
	var it: Dictionary = items[i]
	var tr := track_rect(i)
	var f := clampf((mx - tr.position.x) / tr.size.x, 0.0, 1.0)
	var v := lerpf(float(it["lo"]), float(it["hi"]), f)
	var nv := snappedf(v, float(it["st"]))
	if not is_equal_approx(nv, float(it["get"].call())):
		it["set"].call(nv)
		Sfx.play("ui_move", 0.45, 1.3)

func _activate(i: int) -> void:
	var it: Dictionary = items[i]
	match it["k"]:
		"act":
			Sfx.play("ui_ok", 0.9)
			(it["cb"] as Callable).call()
		"tog", "opt":
			_change(i, 1)
		"buy":
			(it["cb"] as Callable).call()

func go_back() -> void:
	if back_cb.is_valid():
		Sfx.play("ui_move", 0.6, 0.8)
		back_cb.call()

# ---------- aggiornamento (una volta per immagine) ----------
func update(dt: float, mouse: Vector2, mouse_ok: bool) -> void:
	var n := items.size()
	if n == 0:
		return
	if sel >= n or items[sel]["k"] == "gap":
		sel = _step(0, 1)
	var moved := mouse != _mouse_last
	_mouse_last = mouse
	var hov := -1
	if mouse_ok:
		for i in n:
			if items[i]["k"] != "gap" and row_rect(i).has_point(mouse):
				hov = i
				break
	if moved and hov >= 0 and hov != sel and _drag < 0:
		sel = hov
		Sfx.play("ui_move", 0.35, 1.5)
	if Inp.pressed("down"):
		sel = _step(sel, 1)
		Sfx.play("ui_move", 0.45, 1.5)
	elif Inp.pressed("up"):
		sel = _step(sel, -1)
		Sfx.play("ui_move", 0.45, 1.5)
	# sinistra / destra, con ripetizione se tenuti premuti
	var dir := 0
	var l_on := Input.is_action_pressed("left")
	var r_on := Input.is_action_pressed("right")
	if Inp.pressed("left"):
		dir = -1
		_hold = 0.0
		_rep = 0.0
	elif Inp.pressed("right"):
		dir = 1
		_hold = 0.0
		_rep = 0.0
	elif l_on != r_on:
		_hold += dt
		if _hold > 0.4:
			_rep -= dt
			if _rep <= 0.0:
				_rep = 0.07
				dir = -1 if l_on else 1
	else:
		_hold = 0.0
	if dir != 0:
		_change(sel, dir)
	if Inp.pressed("accept"):
		_activate(sel)
	# mouse: clic sulle voci, trascinamento dei cursori
	if mouse_ok and Input.is_action_just_pressed("fire_m") and hov >= 0:
		sel = hov
		var it: Dictionary = items[sel]
		if it["k"] == "sld":
			if track_rect(sel).grow(14.0).has_point(mouse):
				_drag = sel
				_set_from_mouse(sel, mouse.x)
		else:
			_activate(sel)
	if _drag >= 0:
		if Input.is_action_pressed("fire_m"):
			_set_from_mouse(_drag, mouse.x)
		else:
			_drag = -1
	if Inp.pressed("back") or (mouse_ok and Input.is_action_just_pressed("arcane_m")):
		go_back()
