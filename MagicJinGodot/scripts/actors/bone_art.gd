class_name BoneArt
extends RefCounted
# Primitive per disegnare ossa: ossa lunghe, gabbia toracica, cranio, bacino, mani.

const BONE := Color(0.80, 0.76, 0.64)
const BONE_SH := Color(0.42, 0.37, 0.30)
const BONE_HI := Color(0.96, 0.93, 0.82)
const DARK := Color(0.025, 0.02, 0.03)

static var _uv4 := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
static var _uv3 := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])

static func tint(c: Color, fl: float) -> Color:
	return c.lerp(Color.WHITE, fl)

static func quad(ci: CanvasItem, a: Vector2, b: Vector2, c: Vector2, d: Vector2, col: Color) -> void:
	ci.draw_primitive(PackedVector2Array([a, b, c, d]), PackedColorArray([col, col, col, col]), _uv4)

static func tri(ci: CanvasItem, a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	ci.draw_primitive(PackedVector2Array([a, b, c]), PackedColorArray([col, col, col]), _uv3)

# osso lungo: diafisi rastremata con epifisi (nodi) alle estremità
static var _BONE_IDX := PackedInt32Array([0, 1, 3, 0, 3, 2, 2, 3, 5, 2, 5, 4])
static var _bone_cols := PackedColorArray([BONE, BONE, BONE, BONE, BONE, BONE])

static func bone(ci: CanvasItem, a: Vector2, b: Vector2, w: float, fl: float = 0.0, col: Color = BONE) -> void:
	var d := b - a
	var l := d.length()
	if l < 0.01:
		return
	var p := (d / l).orthogonal()
	var c := col if fl == 0.0 else tint(col, fl)
	var sh := BONE_SH if fl == 0.0 else tint(BONE_SH, fl)
	var hi := BONE_HI if fl == 0.0 else tint(BONE_HI, fl)
	var ph := p * (w * 0.5)
	var pm := p * (w * 0.38)
	var m := (a + b) * 0.5
	# diafisi rastremata: due trapezi in un solo gruppo di triangoli
	_bone_cols.fill(c)
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _BONE_IDX, PackedVector2Array([a + ph, a - ph, m + pm, m - pm, b + ph, b - ph]), _bone_cols)
	ci.draw_line(a - p * (w * 0.28), b - p * (w * 0.28), sh, maxf(w * 0.22, 1.0))
	ci.draw_line(a + p * (w * 0.18), b + p * (w * 0.18), hi, maxf(w * 0.14, 0.8))
	ci.draw_circle(a, w * 0.62, c)
	ci.draw_circle(b, w * 0.6, c)
	ci.draw_circle(a - p * (w * 0.2), w * 0.36, sh)

# gabbia toracica vista di profilo: top = base del collo, bot = vita; f = direzione (+1/-1)
static func ribcage(ci: CanvasItem, top: Vector2, bot: Vector2, f: float, fl: float = 0.0) -> void:
	RibArt.draw(ci, top, bot, f, fl)      # geometria costante trasformata in blocco (vedi RibArt)

# geometria fissa del cranio (coordinate locali): cranio, faccia, orbita e naso come ventagli in un solo gruppo di
# triangoli; si trasforma in blocco (Transform2D * PackedVector2Array) e si disegna con una chiamata
static var _sk_pts := PackedVector2Array()
static var _sk_idx := PackedInt32Array()
static var _sk_cols := PackedColorArray()
static var _sk_fl := -1.0
static var _sk_eye := Color(0, 0, 0, 0)
static var _sk_parts: Array = []        # [primo vertice, quanti, tipo] per ricolorare: 0 osso, 1 orbita, 2 naso
static var _sk_jaw := PackedVector2Array([Vector2(-3.0, 6.0), Vector2(7.0, 6.0), Vector2(9.0, 11.0), Vector2(5.0, 14.0), Vector2(-2.0, 12.0)])
static var _sk_shade := PackedVector2Array([Vector2(-9.0, 2.0), Vector2(-4.0, 6.0), Vector2(1.0, 6.5), Vector2(-3.0, 9.0), Vector2(-9.5, 7.0)])
static var _sk_teeth := PackedVector2Array([Vector2(3.0, 6.2), Vector2(3.0, 8.4), Vector2(4.7, 6.2), Vector2(4.7, 8.4), Vector2(6.4, 6.2), Vector2(6.4, 8.4), Vector2(8.1, 6.2), Vector2(8.1, 8.4)])
static var _sk_cracks := PackedVector2Array([Vector2(-3.0, -8.5), Vector2(-1.0, -3.0), Vector2(-6.0, -5.0), Vector2(-3.5, -1.0)])

static func _sk_fan(c: Vector2, pts: PackedVector2Array, kind: int) -> void:
	var base := _sk_pts.size()
	_sk_pts.append(c)
	_sk_pts.append_array(pts)
	var n := pts.size()
	for i in n:
		_sk_idx.append(base)
		_sk_idx.append(base + 1 + i)
		_sk_idx.append(base + 1 + (i + 1) % n)
	_sk_parts.append([base, n + 1, kind])

static func _sk_build() -> void:
	var cr := PackedVector2Array()
	for i in 18:
		var a := TAU * float(i) / 18.0
		cr.append(Vector2(cos(a) * 10.5, sin(a) * 9.6 - 1.0))
	_sk_fan(Vector2(0.0, -1.0), cr, 0)
	_sk_fan(Vector2(6.8, 3.0), PackedVector2Array([Vector2(3.0, -2.0), Vector2(10.5, 0.5), Vector2(11.0, 5.0), Vector2(8.0, 7.0), Vector2(2.0, 6.5)]), 0)
	var ep := PackedVector2Array()
	for i in 10:
		var a := TAU * float(i) / 10.0
		ep.append(Vector2(5.0 + cos(a) * 3.3, -1.2 + sin(a) * 3.6))
	_sk_fan(Vector2(5.0, -1.2), ep, 1)
	_sk_fan(Vector2(9.5, 3.7), PackedVector2Array([Vector2(9.4, 1.8), Vector2(11.2, 4.8), Vector2(8.0, 4.6)]), 2)

# cranio di profilo, c = centro del cranio (f include il verso e la scala, come prima)
static func skull(ci: CanvasItem, c: Vector2, f: float, jaw: float, tilt: float, fl: float = 0.0, eye_hole: Color = DARK) -> void:
	if _sk_pts.is_empty():
		_sk_build()
	var sh := tint(BONE_SH, fl)
	var rot := tilt * f
	var cs := cos(rot)
	var sn := sin(rot)
	var xf := Transform2D(Vector2(f * cs, f * sn), Vector2(-sn, cs), c)
	# mandibola (dietro al cranio): ruota attorno alla cerniera (1, 4)
	var jr := jaw * 0.45
	var rj := Transform2D(jr, Vector2.ZERO)
	var hinge := Vector2(1.0, 4.0)
	var jx := xf * Transform2D(rj.x, rj.y, hinge - rj.basis_xform(hinge))
	ci.draw_colored_polygon(jx * _sk_jaw, sh)
	ci.draw_multiline(jx * _sk_teeth, tint(BONE_HI, fl), 1.0)
	# cranio, faccia, orbita e naso
	if fl != _sk_fl or eye_hole != _sk_eye:
		_sk_fl = fl
		_sk_eye = eye_hole
		var bone_c := tint(BONE, fl)
		_sk_cols.resize(_sk_pts.size())
		for pr in _sk_parts:
			var col := bone_c if pr[2] == 0 else (eye_hole if pr[2] == 1 else DARK)
			for i in int(pr[1]):
				_sk_cols[int(pr[0]) + i] = col
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _sk_idx, xf * _sk_pts, _sk_cols)
	# ombra della nuca e crepe
	ci.draw_colored_polygon(xf * _sk_shade, sh)
	var cr := xf * _sk_cracks
	ci.draw_line(cr[0], cr[1], sh, 1.0)
	ci.draw_line(cr[2], cr[3], sh, 0.9)
	ci.draw_line(xf * Vector2(2.0, -8.5), xf * Vector2(7.0, -6.0), tint(BONE_HI, fl), 1.2)

static func pelvis(ci: CanvasItem, c: Vector2, f: float, fl: float = 0.0) -> void:
	var col := tint(BONE, fl)
	var pts := PackedVector2Array([c + Vector2(-8 * f, -4), c + Vector2(7 * f, -5), c + Vector2(9 * f, 3), c + Vector2(3 * f, 8), c + Vector2(-5 * f, 6)])
	ci.draw_colored_polygon(pts, col)
	ci.draw_circle(c + Vector2(1.5 * f, 0.5), 3.4, DARK)
	ci.draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[4], pts[0]]), tint(BONE_SH, fl), 1.2)

static func hand(ci: CanvasItem, p: Vector2, dir: Vector2, spread: float = 0.5, fl: float = 0.0) -> void:
	var col := tint(BONE, fl)
	ci.draw_circle(p, 2.4, col)
	for i in 3:
		var a := dir.angle() + (float(i) - 1.0) * spread
		ci.draw_line(p, p + Vector2.from_angle(a) * 6.5, col, 1.5)

static func foot(ci: CanvasItem, p: Vector2, f: float, fl: float = 0.0) -> void:
	var col := tint(BONE, fl)
	quad(ci, p + Vector2(-3.0 * f, -4.0), p + Vector2(3.0 * f, -3.0), p + Vector2(11.0 * f, 0.5), p + Vector2(-3.0 * f, 1.0), col)

# straccio di stoffa appeso a una catena verlet
static func rag(ci: CanvasItem, ch: Chain, o: Vector2, w0: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for p in ch.pts:
		pts.append(p - o)
	U.ribbon(ci, pts, w0, w0 * 0.35, col, Color(col.r * 0.6, col.g * 0.6, col.b * 0.6, 0.0))
