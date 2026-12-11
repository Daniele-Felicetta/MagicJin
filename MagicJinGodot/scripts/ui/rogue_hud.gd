class_name RogueHud
extends RefCounted
# Le parti dell'interfaccia solo della discesa: stadio, valute e mappa in alto a destra, reliquie e poteri sotto
# l'anima, l'arcano in basso a destra, il cartellino dell'oggetto a portata di mano e i consigli iniziali.

const OSSA := Color(0.94, 0.89, 0.74)
const CENERE := Color(0.8, 0.74, 0.92)

static func bone_icon(ci: CanvasItem, c: Vector2, r: float, a: float = 1.0) -> void:
	var col := Color(OSSA.r, OSSA.g, OSSA.b, a)
	var d := Vector2(0.7, -0.7) * r
	var side := Vector2(0.28, 0.28) * r
	ci.draw_line(c - d, c + d, col, r * 0.34)
	for tip: Vector2 in [c - d, c + d]:
		ci.draw_circle(tip + side, r * 0.27, col)
		ci.draw_circle(tip - side, r * 0.27, col)

static func ash_icon(ci: CanvasItem, c: Vector2, r: float, t: float, a: float = 1.0) -> void:
	var k := 0.85 + 0.15 * sin(t * 4.0)
	ci.draw_texture_rect(U.glow_tex(), Rect2(c.x - r * 2.2, c.y - r * 2.2, r * 4.4, r * 4.4), false, Color(0.62, 0.45, 1.0, 0.45 * a * k))
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0.0, -1.25) * r, c + Vector2(0.75, 0.2) * r, c + Vector2(0.25, 1.0) * r, c + Vector2(-0.55, 0.8) * r, c + Vector2(-0.7, 0.0) * r]), Color(0.7, 0.64, 0.84, a))
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0.0, -0.55) * r, c + Vector2(0.32, 0.4) * r, c + Vector2(-0.28, 0.45) * r]), Color(1.0, 0.85, 1.0, a * k))

# ---------- in alto a destra ----------
static func panel_right(h: Hud) -> void:
	var g := h.g
	var r := g.run
	var f := UiFont.text()
	var fb := UiFont.bold()
	var x := h.size.x - 60.0
	HudArt.text(h, fb, Vector2(x, 54.0), r.label(), 30, Color(0.93, 0.88, 0.99), 2, 0.0, 6)
	var sub := "punti %06d" % g.score
	if r.curse != "":
		sub = "%s   ·   %s" % [Choices.PATHS[r.curse][0], sub]
	HudArt.text(h, f, Vector2(x, 88.0), sub, 22, Color(0.74, 0.68, 0.86), 2, 0.0, 4)
	var cs := str(r.cenere)
	HudArt.text(h, fb, Vector2(x, 134.0), cs, 32, CENERE, 2, 0.0, 6)
	var xx := x - fb.get_string_size(cs, 0, -1.0, 32).x - 20.0
	ash_icon(h, Vector2(xx, 124.0), 11.0, h.t)
	var os := str(r.ossa)
	xx -= 42.0
	HudArt.text(h, fb, Vector2(xx, 134.0), os, 32, OSSA, 2, 0.0, 6)
	bone_icon(h, Vector2(xx - fb.get_string_size(os, 0, -1.0, 32).x - 24.0, 124.0), 13.0)
	var used := Minimap.draw(h, g, Vector2(x - 12.0, 172.0), h.t)
	h.combo_panel(x, 172.0 + used + 72.0)

# ---------- reliquie e poteri (sotto l'anima) ----------
static func relics(h: Hud) -> void:
	var g := h.g
	var y := 232.0 if g.boons.is_empty() else 286.0
	var i := 0
	for id in g.run.powers:
		_badge(h, _slot(i, y), "power", id, Powers.COLOR[id])
		i += 1
	for id in g.run.items:
		_badge(h, _slot(i, y), "relic", id, Items.color(id))
		i += 1

static func _slot(i: int, y: float) -> Vector2:
	return Vector2(86.0 + float(i % 9) * 50.0, y + float(i / 9) * 52.0)

static func _badge(h: Hud, c: Vector2, kind: String, id: String, col: Color) -> void:
	h.draw_circle(c, 23.0, HudArt.BRONZE)
	h.draw_circle(c, 20.0, Color(0.04, 0.03, 0.06))
	ItemArt.draw(h, kind, id, c, 13.0, h.t, 1.0)
	h.draw_arc(c, 22.0, 0.0, TAU, 24, Color(col.r, col.g, col.b, 0.85), 1.8)

# ---------- l'arcano (Q) ----------
static func arcano(h: Hud) -> void:
	var g := h.g
	var r := g.run
	var c := Vector2(h.size.x - 130.0, h.size.y - 118.0)
	var rad := 44.0
	h.draw_circle(c, rad + 5.0, HudArt.BRONZE)
	h.draw_circle(c, rad, Color(0.04, 0.03, 0.06))
	var label := "nessun arcano"
	var col := Color(0.6, 0.55, 0.74, 0.85)
	if r.arcano == "":
		HudArt.text(h, UiFont.title(), c + Vector2(0.0, 18.0), "?", 54, Color(0.5, 0.45, 0.64, 0.8), 1, -1.0, 4)
	else:
		col = Arcana.COLOR[r.arcano]
		var left := g.player.cd_arcano
		var frac := clampf(left / Arcana.cooldown(g), 0.0, 1.0)
		var ready := frac <= 0.0
		if ready:
			var k := 0.8 + 0.2 * sin(h.t * 4.0)
			h.draw_texture_rect(U.glow_tex(), Rect2(c.x - 78.0, c.y - 78.0, 156.0, 156.0), false, Color(col.r, col.g, col.b, 0.35 * k))
		ItemArt.draw(h, "arcano", r.arcano, c, 28.0, h.t, 1.0 if ready else 0.45)
		if not ready:
			HudArt.pie(h, c, rad, frac, Color(0.0, 0.0, 0.0, 0.6))
			HudArt.text(h, UiFont.bold(), c + Vector2(0.0, 11.0), str(ceili(left)), 32, Color(0.95, 0.92, 1.0), 1, -1.0, 6)
		label = "%s %s" % [Arcana.NAME[r.arcano], Arcana.ROMAN[r.arcano_lvl - 1]]
	h.draw_arc(c, rad + 2.0, 0.0, TAU, 40, HudArt.BRONZE_HI, 1.5)
	HudArt.text(h, UiFont.bold(), Vector2(c.x, c.y + 76.0), "Q", 28, Hud.BONE, 1, 0.0, 5)
	HudArt.text(h, UiFont.text(), Vector2(h.size.x - 40.0, c.y + 102.0), label, 21, Color(col.r, col.g, col.b, 0.95), 2, 0.0, 4)

# ---------- cartellino dell'oggetto vicino ----------
static func prompt(h: Hud) -> void:
	var g := h.g
	var it := g.focus_interact
	if it == null or not is_instance_valid(it) or g.state != "play":
		return
	var at := (it.position + Vector2(0.0, -196.0) - (g.cam_pos + g.cam.offset)) * g.cam.zoom.x + h.size * 0.5
	var label := it.label()
	var info := it.info()
	var poor := it is ShopStand and g.run.ossa < (it as ShopStand).price
	var f := UiFont.bold()
	var lw := f.get_string_size(label, 0, -1.0, 28).x
	var w := lw + 96.0
	if info != "":
		w = maxf(w, UiFont.text().get_string_size(info, 0, -1.0, 22).x + 48.0)
	var hh := 54.0 if info == "" else 86.0
	at.x = clampf(at.x, w * 0.5 + 20.0, h.size.x - w * 0.5 - 20.0)
	at.y = clampf(at.y, 150.0, h.size.y - 240.0)
	var r := Rect2(at - Vector2(w, hh) * 0.5, Vector2(w, hh))
	MenuDraw.panel(h, r, 0.95)
	var ky := r.position.y + 27.0
	var kx := at.x - (lw + 44.0) * 0.5
	h.draw_rect(Rect2(kx, ky - 16.0, 32.0, 32.0), Color(0.92, 0.84, 0.6))
	HudArt.text(h, f, Vector2(kx + 16.0, ky + 8.0), "E", 23, Color(0.1, 0.06, 0.12), 1, -1.0, 0)
	HudArt.text(h, f, Vector2(kx + 44.0, ky + 10.0), label, 28, Color(1.0, 0.5, 0.52) if poor else Color(0.96, 0.92, 0.84), 0, -1.0, 5)
	if info != "":
		HudArt.text(h, UiFont.text(), Vector2(at.x, ky + 43.0), info, 22, Color(0.8, 0.75, 0.92), 1, -1.0, 5)

# ---------- consigli all'inizio della discesa ----------
static func hints(h: Hud) -> void:
	if h.hint_t <= 0.0 or h.g.state != "play":
		return
	var a := clampf(h.hint_t / 2.0, 0.0, 1.0) * 0.9
	var f := UiFont.text()
	var c := Color(0.8, 0.76, 0.9, a)
	var cx := h.size.x * 0.5
	var y := h.size.y - 306.0
	HudArt.text(h, f, Vector2(cx, y), "Esplora le stanze, raccogli reliquie e grimori, abbatti il boss di ogni piano. Quando cadi resta solo la cenere.", 26, Color(0.95, 0.86, 0.62, a), 1, -1.0, 5)
	HudArt.text(h, f, Vector2(cx, y + 38.0), "A / D  muoviti    ·    SPAZIO  salta (anche in aria e contro i muri)    ·    MAIUSC  Passo d'ombra", 26, c, 1, -1.0, 5)
	HudArt.text(h, f, Vector2(cx, y + 76.0), "J  fiamma    ·    K  energia viola    ·    L  anime    ·    Q  arcano    ·    E  apri, compra, bevi", 26, c, 1, -1.0, 5)
