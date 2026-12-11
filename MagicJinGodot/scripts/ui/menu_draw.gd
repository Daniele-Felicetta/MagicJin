class_name MenuDraw
extends RefCounted
# Disegno dei menu: voci centrate (titolo, pausa) o a due colonne con valori e cursori (impostazioni).

const SEL := Color(1.0, 0.95, 0.86)
const DIM := Color(0.70, 0.64, 0.82)
const GOLD := Color(0.95, 0.84, 0.58)
const VIOLET := Color(0.72, 0.5, 1.0)

static func panel(ci: CanvasItem, r: Rect2, a: float = 1.0) -> void:
	ci.draw_rect(r, Color(0.025, 0.018, 0.06, 0.74 * a))
	ci.draw_rect(r, Color(HudArt.BRONZE_HI.r, HudArt.BRONZE_HI.g, HudArt.BRONZE_HI.b, 0.8 * a), false, 2.0)
	ci.draw_rect(r.grow(-7.0), Color(HudArt.BRONZE.r, HudArt.BRONZE.g, HudArt.BRONZE.b, 0.9 * a), false, 1.5)
	for c in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
		ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -9), c + Vector2(9, 0), c + Vector2(0, 9), c + Vector2(-9, 0)]), Color(GOLD.r, GOLD.g, GOLD.b, 0.85 * a))

static func _bar(ci: CanvasItem, r: Rect2, col: Color) -> void:
	var none := Color(col.r, col.g, col.b, 0.0)
	var h := r.size.y
	ci.draw_primitive(PackedVector2Array([r.position, r.position + Vector2(r.size.x * 0.5, 0), r.position + Vector2(r.size.x * 0.5, h), r.position + Vector2(0, h)]), PackedColorArray([none, col, col, none]), HudArt._uv4)
	ci.draw_primitive(PackedVector2Array([r.position + Vector2(r.size.x * 0.5, 0), r.position + Vector2(r.size.x, 0), r.position + Vector2(r.size.x, h), r.position + Vector2(r.size.x * 0.5, h)]), PackedColorArray([col, none, none, col]), HudArt._uv4)

static func _arrow(ci: CanvasItem, c: Vector2, dir: float, s: float, col: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(dir * s, 0), c + Vector2(-dir * s * 0.6, -s), c + Vector2(-dir * s * 0.6, s)]), col)

static func _label_y(r: Rect2, size: int) -> float:
	return r.position.y + r.size.y * 0.5 + float(size) * 0.3

# disegna la lista di voci di m. a = trasparenza generale (dissolvenza in entrata)
static func items(ci: CanvasItem, m: Menu, view: Vector2, t: float, a: float = 1.0) -> void:
	var size := 30 if m.wide else 44
	for i in m.items.size():
		var it: Dictionary = m.items[i]
		if it["k"] == "gap":
			continue
		var r := m.row_rect(i)
		var on := i == m.sel
		var col := (SEL if on else DIM)
		col.a = a
		if on:
			var pulse := 0.8 + 0.2 * sin(t * 4.0)
			_bar(ci, Rect2(r.position.x, r.position.y + 4.0, r.size.x, r.size.y - 8.0), Color(VIOLET.r, VIOLET.g, VIOLET.b, 0.24 * pulse * a))
			ci.draw_line(r.position + Vector2(r.size.x * 0.08, r.size.y - 5.0), r.position + Vector2(r.size.x * 0.92, r.size.y - 5.0), Color(VIOLET.r, VIOLET.g, VIOLET.b, 0.55 * a), 1.5)
		var base := _label_y(r, size)
		if not m.wide:
			var f := UiFont.bold() if on else UiFont.text()
			HudArt.text(ci, f, Vector2(view.x * 0.5, base), String(it["t"]), size + (4 if on else 0), col, 1, -1.0, 7)
			if on:
				var hw := f.get_string_size(String(it["t"]), 0, -1.0, size + 4).x * 0.5 + 38.0
				var cy := r.position.y + r.size.y * 0.5
				for sgn in [-1.0, 1.0]:
					var dc := Vector2(view.x * 0.5 + sgn * hw, cy)
					ci.draw_colored_polygon(PackedVector2Array([dc + Vector2(0, -9), dc + Vector2(9, 0), dc + Vector2(0, 9), dc + Vector2(-9, 0)]), Color(GOLD.r, GOLD.g, GOLD.b, a))
					ci.draw_line(dc + Vector2(sgn * 16.0, 0), dc + Vector2(sgn * 70.0, 0), Color(GOLD.r, GOLD.g, GOLD.b, 0.6 * a), 1.5)
			continue
		var fnt := UiFont.bold() if on else UiFont.text()
		HudArt.text(ci, fnt, Vector2(r.position.x + 26.0, base), String(it["t"]), size, col, 0, -1.0, 6)
		var k: String = it["k"]
		var vcol := (GOLD if on else Color(0.8, 0.74, 0.62))
		vcol.a = a
		if k == "buy":
			SantuarioPage.draw_row(ci, it, r, base, on, t, a)
		elif k == "tog" or k == "opt":
			var vt := m.value_text(i)
			var xr := r.end.x - 52.0
			HudArt.text(ci, fnt, Vector2(xr, base), vt, size, vcol, 2, 0.0, 6)
			if on:
				var sw := fnt.get_string_size(vt, 0, -1.0, size).x
				var cy2 := r.position.y + r.size.y * 0.5
				_arrow(ci, Vector2(xr - sw - 22.0, cy2), -1.0, 8.0, Color(GOLD.r, GOLD.g, GOLD.b, a))
				_arrow(ci, Vector2(r.end.x - 26.0, cy2), 1.0, 8.0, Color(GOLD.r, GOLD.g, GOLD.b, a))
		elif k == "sld":
			var tr := m.track_rect(i)
			var fr := m.slider_frac(it)
			ci.draw_rect(tr, Color(0.02, 0.015, 0.05, 0.95 * a))
			ci.draw_rect(tr, Color(HudArt.BRONZE_HI.r, HudArt.BRONZE_HI.g, HudArt.BRONZE_HI.b, a), false, 1.5)
			var fw := tr.size.x * fr
			if fw > 1.0:
				ci.draw_primitive(PackedVector2Array([tr.position, tr.position + Vector2(fw, 0), tr.position + Vector2(fw, tr.size.y), tr.position + Vector2(0, tr.size.y)]),
					PackedColorArray([Color(0.3, 0.08, 0.7, a), Color(0.78, 0.5, 1.0, a), Color(0.55, 0.3, 0.9, a), Color(0.2, 0.05, 0.5, a)]), HudArt._uv4)
			var kn := Vector2(tr.position.x + fw, tr.position.y + tr.size.y * 0.5)
			if on:
				ci.draw_texture_rect(U.glow_tex(), Rect2(kn.x - 26.0, kn.y - 26.0, 52.0, 52.0), false, Color(0.7, 0.5, 1.0, 0.6 * a))
			ci.draw_circle(kn, 10.0, Color(GOLD.r, GOLD.g, GOLD.b, a))
			ci.draw_circle(kn, 5.0, Color(0.2, 0.1, 0.3, a))
			HudArt.text(ci, fnt, Vector2(r.end.x - 34.0, base), m.value_text(i), 24, vcol, 2, 0.0, 5)

# suggerimento della voce selezionata e barra dei tasti in fondo allo schermo
static func footer(ci: CanvasItem, m: Menu, view: Vector2, a: float = 1.0) -> void:
	if m.sel >= 0 and m.sel < m.items.size():
		var h := String(m.items[m.sel].get("h", ""))
		if h != "":
			HudArt.text(ci, UiFont.text(), Vector2(view.x * 0.5, m.end_y() + (66.0 if m.wide else 46.0)), h, 26, Color(0.78, 0.72, 0.9, 0.9 * a), 1, -1.0, 5)
	var keys := m.foot if m.foot != "" else "↑ ↓ scegli     ← → cambia     INVIO conferma     ESC indietro"
	HudArt.text(ci, UiFont.text(), Vector2(view.x * 0.5, view.y - 36.0), keys, 24, Color(0.62, 0.58, 0.74, 0.85 * a), 1, -1.0, 5)

# pagina informativa: righe ["h", "titolo"] oppure ["k", "tasti", "azione"]; ritorna la y finale
static func lines(ci: CanvasItem, m: Menu, view: Vector2, y0: float, a: float = 1.0) -> float:
	var y := y0
	var mid := view.x * 0.5
	for ln in m.lines:
		if ln[0] == "h":
			y += 6.0
			HudArt.text(ci, UiFont.bold(), Vector2(mid, y), String(ln[1]), 29, Color(GOLD.r, GOLD.g, GOLD.b, a), 1, -1.0, 6)
			HudArt.flourish(ci, Vector2(mid, y + 11.0), 150.0, Color(0.7, 0.55, 0.92, 0.6 * a))
			y += 40.0
		else:
			HudArt.text(ci, UiFont.bold(), Vector2(mid - 28.0, y), String(ln[1]), 26, Color(0.98, 0.9, 0.7, a), 2, 0.0, 5)
			HudArt.text(ci, UiFont.text(), Vector2(mid + 28.0, y), String(ln[2]), 26, Color(0.84, 0.8, 0.94, a), 0, -1.0, 5)
			y += 34.0
	return y
