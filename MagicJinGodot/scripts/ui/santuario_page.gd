class_name SantuarioPage
extends RefCounted
# Il Santuario: la Cenere riportata dalle discese compra potenziamenti che restano per sempre.

static func build(s: Screens) -> Menu:
	var m := Menu.new()
	m.title = "Santuario"
	m.wide = true
	m.width = 1100.0
	m.row_h = 56.0
	m.foot = "↑ ↓ scegli     INVIO o clic: offri la cenere     ESC indietro"
	for u: Dictionary in Meta.UPGRADES:
		var id: String = u["id"]
		m.add_buy(String(u["name"]), id, func(): SantuarioPage._buy(s, id), String(u["desc"]))
	m.add_gap()
	m.add_act("Indietro", func(): s.back())
	m.back_cb = func(): s.back()
	return m

static func _buy(s: Screens, id: String) -> void:
	if Meta.cost(id) < 0:
		Sfx.play("ui_move", 0.6, 0.7)
		s.toast("Già al massimo")
	elif Meta.buy(id):
		Sfx.play("relic", 0.9)
		s.toast("%s: offerta accettata" % Meta.upgrade(id)["name"])
	else:
		Sfx.play("ui_move", 0.8, 0.5)
		s.toast("Non basta la cenere")

# titolo, cenere disponibile e primati sopra le voci
static func header(s: Screens, top: float) -> void:
	var cx := s.size.x * 0.5
	s._ctext(UiFont.title(), top - 142.0, "Santuario", 100, Color(0.9, 0.85, 1.0), 12)
	var amount := "Cenere  %d" % Meta.cenere
	var f := UiFont.bold()
	var w := f.get_string_size(amount, 0, -1.0, 40).x
	RogueHud.ash_icon(s, Vector2(cx - w * 0.5 - 28.0, top - 82.0), 14.0, s.t)
	HudArt.text(s, f, Vector2(cx, top - 68.0), amount, 40, RogueHud.CENERE, 1, -1.0, 7)
	var rec := "discese  %d   ·   vittorie  %d" % [Meta.runs, Meta.wins]
	if Meta.best_score > 0:
		rec += "   ·   record  %06d" % Meta.best_score
	HudArt.text(s, UiFont.text(), Vector2(cx, top - 40.0), rec, 22, Color(0.66, 0.6, 0.8), 1, -1.0, 4)

# riga di un potenziamento: gradini presi (rombi) e prezzo del prossimo
static func draw_row(ci: CanvasItem, it: Dictionary, r: Rect2, base: float, on: bool, t: float, a: float) -> void:
	var id: String = it["id"]
	var costs: Array = Meta.upgrade(id)["costs"]
	var lv := Meta.level(id)
	var cy := r.position.y + r.size.y * 0.5
	var px := r.position.x + r.size.x * 0.6
	for i in costs.size():
		var c := Vector2(px + float(i) * 30.0, cy)
		var pts := PackedVector2Array([c + Vector2(0.0, -10.0), c + Vector2(10.0, 0.0), c + Vector2(0.0, 10.0), c + Vector2(-10.0, 0.0)])
		ci.draw_colored_polygon(pts, Color(0.95, 0.8, 0.45, a) if i < lv else Color(0.1, 0.07, 0.18, a))
		pts.append(pts[0])
		ci.draw_polyline(pts, Color(0.72, 0.6, 0.9, a), 1.5)
	var xr := r.end.x - 28.0
	var f := UiFont.bold() if on else UiFont.text()
	var cost := Meta.cost(id)
	if cost < 0:
		HudArt.text(ci, f, Vector2(xr, base), "completo", 28, Color(0.64, 1.0, 0.76, a), 2, 0.0, 5)
		return
	var s := str(cost)
	var col := Color(0.96, 0.87, 0.62, a) if Meta.cenere >= cost else Color(0.84, 0.42, 0.48, a)
	HudArt.text(ci, f, Vector2(xr, base), s, 30, col, 2, 0.0, 5)
	RogueHud.ash_icon(ci, Vector2(xr - f.get_string_size(s, 0, -1.0, 30).x - 22.0, cy), 9.0, t, a)
