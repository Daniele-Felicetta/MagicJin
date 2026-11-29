class_name HudArt
extends RefCounted
# Elementi grafici dell'interfaccia: cuori, ampolla di anima, sigilli degli incantesimi, testo con ombra.

static var _heart := PackedVector2Array()
static var _uv3 := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
static var _uv4 := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])

const BRONZE := Color(0.22, 0.16, 0.12)
const BRONZE_HI := Color(0.55, 0.42, 0.28)

static func heart_pts() -> PackedVector2Array:
	if _heart.is_empty():
		for i in 40:
			var t := TAU * float(i) / 40.0
			var x := 16.0 * pow(sin(t), 3.0)
			var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
			_heart.append(Vector2(x, y) / 17.0)
	return _heart

# ventagli di triangoli: un solo gruppo (indici condivisi, che crescono solo quando serve) invece di un draw_primitive per triangolo
static var _fan_cache := {}                   # numero di triangoli -> indici (0, i+1, i+2)
static var _hfan := PackedVector2Array()      # cuore unitario: centro, contorno, primo punto ripetuto
static var _hrim := PackedVector2Array()      # contorno chiuso

static func fan_indices(tris: int) -> PackedInt32Array:
	var a = _fan_cache.get(tris)
	if a == null:
		var ia := PackedInt32Array()
		ia.resize(tris * 3)
		for i in tris:
			ia[i * 3] = 0
			ia[i * 3 + 1] = i + 1
			ia[i * 3 + 2] = i + 2
		_fan_cache[tris] = ia
		return ia
	return a

# ventaglio di triangoli attorno al primo punto (pts[0] = centro), con un colore per vertice, in una sola chiamata
static func fan(ci: CanvasItem, pts: PackedVector2Array, cols: PackedColorArray) -> void:
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), fan_indices(pts.size() - 2), pts, cols)

static func heart(ci: CanvasItem, c: Vector2, s: float, inner: Color, outer: Color, outline: Color = Color(0.1, 0.01, 0.03)) -> void:
	var pts := heart_pts()
	if _hfan.is_empty():
		_hfan.append(Vector2(0.0, -0.08))
		_hfan.append_array(pts)
		_hfan.append(pts[0])
		_hrim.append_array(pts)
		_hrim.append(pts[0])
	var xf := Transform2D(0.0, Vector2(s, s), 0.0, c)
	var cols := PackedColorArray()
	cols.resize(_hfan.size())
	cols.fill(outer)
	cols[0] = inner
	fan(ci, xf * _hfan, cols)
	ci.draw_polyline(xf * _hrim, outline, 2.5)
	ci.draw_circle(c + Vector2(-0.38, -0.42) * s, 0.13 * s, Color(1, 1, 1, 0.32 * inner.a))

static func heart_empty(ci: CanvasItem, c: Vector2, s: float) -> void:
	heart(ci, c, s * 0.92, Color(0.06, 0.02, 0.04, 0.85), Color(0.03, 0.01, 0.02, 0.85), Color(0.35, 0.07, 0.12))
	ci.draw_polyline(PackedVector2Array([c + Vector2(-0.05, -0.55) * s, c + Vector2(0.12, -0.2) * s, c + Vector2(-0.08, 0.05) * s, c + Vector2(0.06, 0.4) * s]), Color(0.35, 0.07, 0.12), 2.0)

# ampolla orizzontale: frac 0..1, t = tempo per l'animazione
static func vial(ci: CanvasItem, r: Rect2, frac: float, t: float, lo: Color, hi: Color) -> void:
	var h := r.size.y
	ci.draw_rect(Rect2(r.position - Vector2(5, 5), r.size + Vector2(10, 10)), BRONZE)
	ci.draw_rect(Rect2(r.position - Vector2(5, 5), r.size + Vector2(10, 10)), BRONZE_HI, false, 1.5)
	ci.draw_rect(r, Color(0.02, 0.015, 0.05))
	var w := r.size.x * clampf(frac, 0.0, 1.0)
	if w > 1.0:
		var x0 := r.position.x
		var y0 := r.position.y
		ci.draw_primitive(PackedVector2Array([Vector2(x0, y0), Vector2(x0 + w, y0), Vector2(x0 + w, y0 + h), Vector2(x0, y0 + h)]),
			PackedColorArray([lo, hi, hi.darkened(0.25), lo.darkened(0.25)]), _uv4)
		var pts := PackedVector2Array()
		for i in 9:
			var yy := y0 + h * float(i) / 8.0
			pts.append(Vector2(x0 + w + sin(t * 5.0 + float(i) * 1.1) * 2.5 - 1.5, yy))
		ci.draw_polyline(pts, Color(hi.r * 1.4, hi.g * 1.4, hi.b * 1.4, 0.85), 3.0)
		for k in 6:
			var bx := x0 + fposmod(float(k) * 53.0 + t * (14.0 + float(k) * 3.0), maxf(w, 1.0))
			var by := y0 + h * (0.25 + 0.5 * fposmod(sin(float(k) * 12.3) * 9.0, 1.0))
			ci.draw_circle(Vector2(bx, by), 1.6 + float(k % 3) * 0.6, Color(1, 1, 1, 0.28))
	ci.draw_rect(Rect2(r.position.x, r.position.y, r.size.x, h * 0.3), Color(1, 1, 1, 0.1))
	for i in range(1, 10):
		var tx := r.position.x + r.size.x * float(i) / 10.0
		ci.draw_line(Vector2(tx, r.end.y - 5.0), Vector2(tx, r.end.y), Color(0, 0, 0, 0.5), 1.0)
	ci.draw_circle(r.position + Vector2(-6, h * 0.5), h * 0.78, BRONZE)
	ci.draw_circle(r.position + Vector2(-6, h * 0.5), h * 0.5, hi.darkened(0.35))
	ci.draw_arc(r.position + Vector2(-6, h * 0.5), h * 0.78, 0.0, TAU, 20, BRONZE_HI, 1.5)

# cerchietto di un servo vivo: si assottiglia quando sta per svanire
static func pip(ci: CanvasItem, c: Vector2, k: float) -> void:
	ci.draw_circle(c, 9.0, BRONZE)
	ci.draw_circle(c, 6.5, Color(0.05, 0.3, 0.28, 0.9))
	ci.draw_circle(c, 6.5 * k, Color(0.5, 1.2, 1.0, 0.95))

static func pie(ci: CanvasItem, c: Vector2, r: float, frac: float, col: Color) -> void:
	if frac <= 0.0:
		return
	var n := maxi(int(48.0 * frac), 2)
	var pts := PackedVector2Array()
	pts.resize(n + 2)
	pts[0] = c
	for i in n + 1:
		pts[i + 1] = c + Vector2.from_angle(-PI * 0.5 + TAU * frac * float(i) / float(n)) * r
	var cols := PackedColorArray()
	cols.resize(n + 2)
	cols.fill(col)
	fan(ci, pts, cols)

# sigillo circolare di un incantesimo
static func sigil(ci: CanvasItem, c: Vector2, r: float, col: Color, kind: int, cd: float, ok: bool, t: float, charge: float, lit: bool = false) -> void:
	ci.draw_circle(c, r + 5.0, BRONZE)
	ci.draw_circle(c, r, Color(0.04, 0.03, 0.06))
	ci.draw_arc(c, r + 2.0, 0.0, TAU, 40, BRONZE_HI, 1.5)
	var k := 1.0 if ok else 0.35
	if kind == 0:
		FlameArt.draw(ci, c + Vector2(0.0, r * 0.45), r * 1.05 * k + 6.0, r * 0.95, t, 0.0, 0, 0.0)
	elif kind == 2:
		# anime erranti: un teschio verde con tre fuochi fatui che gli girano attorno
		var pulse := 0.85 + 0.15 * sin(t * 3.0)
		ci.draw_texture_rect(U.glow_tex(), Rect2(c.x - r * 0.95, c.y - r * 0.95, r * 1.9, r * 1.9), false, Color(col.r, col.g, col.b, 0.6 * k * pulse))
		var bone := Color(0.86, 1.0, 0.9, k)
		var hole := Color(0.02, 0.16, 0.08, k)
		ci.draw_circle(c + Vector2(0.0, -r * 0.08), r * 0.36, bone)
		ci.draw_rect(Rect2(c.x - r * 0.17, c.y + r * 0.18, r * 0.34, r * 0.2), bone)
		ci.draw_circle(c + Vector2(-r * 0.14, -r * 0.1), r * 0.1, hole)
		ci.draw_circle(c + Vector2(r * 0.14, -r * 0.1), r * 0.1, hole)
		for i in 3:
			var a := t * 1.4 + float(i) * TAU / 3.0
			ci.draw_circle(c + Vector2.from_angle(a) * r * 0.72, 3.4, Color(0.7, 1.0, 0.85, k))
	elif kind == 4:
		# risveglio: una mano scheletrica che esce dalla terra, accesa quando ci sono resti a portata
		var pulse := 0.8 + 0.2 * sin(t * 3.5)
		var lk := 1.0 if lit else 0.5
		ci.draw_texture_rect(U.glow_tex(), Rect2(c.x - r * 0.95, c.y - r * 0.95, r * 1.9, r * 1.9), false, Color(col.r, col.g, col.b, 0.65 * k * lk * pulse))
		var bone := Color(0.86, 1.0, 0.92, k)
		ci.draw_circle(c + Vector2(0.0, r * 0.2), r * 0.22, bone)
		for i in 4:
			var fx := (float(i) - 1.5) * r * 0.17
			var fl := r * (0.4 + 0.12 * (1.0 - absf(float(i) - 1.5) / 1.5))
			ci.draw_line(c + Vector2(fx, r * 0.12), c + Vector2(fx * 1.25, r * 0.12 - fl), bone, 3.0)
		ci.draw_line(c + Vector2(-r * 0.2, r * 0.24), c + Vector2(-r * 0.46, -r * 0.06), bone, 3.0)
		ci.draw_line(c + Vector2(-r * 0.58, r * 0.5), c + Vector2(r * 0.58, r * 0.5), Color(0.34, 0.24, 0.18, k), 4.0)
	elif kind == 3:
		# passo d'ombra: tre cunei che scattano in avanti
		ci.draw_texture_rect(U.glow_tex(), Rect2(c.x - r * 0.95, c.y - r * 0.95, r * 1.9, r * 1.9), false, Color(col.r, col.g, col.b, 0.4 * k))
		for i in 3:
			var dx := (float(i) - 1.0) * r * 0.42
			var al := (0.45 + 0.55 * float(i) / 2.0) * k
			ci.draw_polyline(PackedVector2Array([c + Vector2(-r * 0.22 + dx, -r * 0.4), c + Vector2(r * 0.16 + dx, 0.0), c + Vector2(-r * 0.22 + dx, r * 0.4)]), Color(0.9, 0.85, 1.0, al), 4.0)
	else:
		var pulse := 0.85 + 0.15 * sin(t * 4.0)
		ci.draw_texture_rect(U.glow_tex(), Rect2(c.x - r * 0.95, c.y - r * 0.95, r * 1.9, r * 1.9), false, Color(col.r, col.g, col.b, 0.75 * k * pulse))
		ci.draw_circle(c, r * 0.3, Color(0.9, 0.8, 1.0, k))
		for i in 4:
			var a := PI * 0.5 * float(i) + t * 0.6
			ci.draw_line(c + Vector2.from_angle(a) * r * 0.3, c + Vector2.from_angle(a) * r * 0.8, Color(col.r, col.g, col.b, 0.8 * k), 2.0)
		ci.draw_circle(c + Vector2.from_angle(-t * 1.8) * r * 0.68, 3.0, Color(1, 1, 1, k))
	pie(ci, c, r, cd, Color(0, 0, 0, 0.62))
	if not ok:
		ci.draw_arc(c, r, 0.0, TAU, 40, Color(0.9, 0.15, 0.2, 0.8), 3.0)
	if charge > 0.0:
		ci.draw_arc(c, r + 9.0, -PI * 0.5, -PI * 0.5 + TAU * charge, 48, Color(0.85, 0.65, 1.0), 6.0)

# testo con ombra; align 0 = sinistra, 1 = centro (nella larghezza w), 2 = destra
static func text(ci: CanvasItem, font: Font, p: Vector2, s: String, size: int, col: Color, align: int = 0, w: float = -1.0, outline: int = 6) -> void:
	var pos := p
	var al := align
	var ww := w
	if w <= 0.0 and align != 0:
		var sw := font.get_string_size(s, 0, -1.0, size).x
		pos.x = p.x - (sw if align == 2 else sw * 0.5)
		al = 0
		ww = -1.0
	if outline > 0:
		ci.draw_string_outline(font, pos + Vector2(0, 2), s, al, ww, size, outline, Color(0, 0, 0, col.a * 0.85))
	ci.draw_string(font, pos, s, al, ww, size, col)

# linea decorativa con rombo centrale
static func flourish(ci: CanvasItem, c: Vector2, half: float, col: Color) -> void:
	ci.draw_line(c + Vector2(-half, 0), c + Vector2(-14, 0), col, 2.0)
	ci.draw_line(c + Vector2(14, 0), c + Vector2(half, 0), col, 2.0)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -8), c + Vector2(10, 0), c + Vector2(0, 8), c + Vector2(-10, 0)]), col)
