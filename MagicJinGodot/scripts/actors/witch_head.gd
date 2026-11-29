class_name WitchHead
extends RefCounted
# Testa della necromante: cappuccio a punta con orlo strappato, volto per meta' teschio (muso, denti, orbita vuota)
# e per meta' carne in decomposizione cucita con filo. Disegnata di profilo; x = in avanti, y = in basso.
# Le parti fisse (cappuccio, muso, orbita, carne) sono ventagli di triangoli in coordinate locali costanti: si
# trasformano in blocco (Transform2D * PackedVector2Array, in C++) e si disegnano con UNA chiamata. Solo mandibola,
# bocca e denti, che dipendono da jaw_open, si costruiscono ogni volta.

const FLESH := Color(0.31, 0.39, 0.27)
const FLESH_SH := Color(0.13, 0.17, 0.14)
const VEIN := Color(0.50, 0.20, 0.60)
const HOLE := Color(0.015, 0.008, 0.025)
const THREAD := Color(0.82, 0.78, 0.68)
const NIGHT := Color(0.010, 0.006, 0.018)

const HOOD := [[-11, 13], [-15, 5], [-15.5, -4], [-12.5, -13], [-6, -20], [0, -23.5], [6, -20.5], [11.5, -14], [14, -6], [13.5, 2], [12, 8], [8.5, 12.5], [3, 14], [-4, 15]]
const INNER := [[-9, 11], [-12, 3], [-11.5, -6], [-7, -13], [-1, -17], [6, -15], [10.5, -9], [12, -2], [11, 6], [8, 11], [2, 12.5], [-5, 12.5]]
const MUZZLE := [[3.5, -4], [8.5, -3.8], [11.5, 0.5], [11.8, 4.5], [10.5, 7.2], [6.5, 8], [3, 6], [2.2, 1]]
const FLESH_PTS := [[-4, -9], [3, -11], [8.5, -8.5], [9.4, -5.6], [8.0, -4.9], [6.6, -5.9], [5.2, -4.7], [3.8, -5.7], [2.6, -3.0], [1.0, -1.6], [-0.4, 1.8], [-2.6, 3.6], [-5.0, 3.0], [-6.5, -2.0]]

static var f := 1.0
static var rot := 0.0
static var hd := Vector2.ZERO
static var xf := Transform2D.IDENTITY

# geometria fissa, costruita una volta sola
static var _pts := PackedVector2Array()
static var _cols := PackedColorArray()
static var _idx := PackedInt32Array()
static var _edge := PackedVector2Array([Vector2(0.0, -23.0), Vector2(6.0, -20.2), Vector2(11.5, -14.0), Vector2(14.0, -6.0), Vector2(13.6, 2.0), Vector2(12.2, 8.0)])
static var _veins: Array = [
	PackedVector2Array([Vector2(-3.0, -7.0), Vector2(0.0, -5.0), Vector2(1.8, -2.2)]),
	PackedVector2Array([Vector2(4.0, -9.0), Vector2(6.0, -7.2), Vector2(5.6, -6.0)]),
	PackedVector2Array([Vector2(-1.0, 0.0), Vector2(-3.5, 1.5)]),
]
static var _thread := PackedVector2Array([Vector2(6.9, -6.6), Vector2(7.9, -4.3), Vector2(4.4, -5.9), Vector2(5.3, -3.6), Vector2(2.4, -4.3), Vector2(3.4, -2.3)])

static func P(x: float, y: float) -> Vector2:
	return xf * Vector2(x, y)

static func _fan_c(c: Vector2, pts: Array, col: Color, scale: float = 1.0, shift: Vector2 = Vector2.ZERO) -> void:
	var base := _pts.size()
	_pts.append(c)
	for p in pts:
		_pts.append(Vector2(float(p[0]) * scale + shift.x, float(p[1]) * scale + shift.y))
	var n := pts.size()
	for i in n:
		_idx.append(base)
		_idx.append(base + 1 + i)
		_idx.append(base + 1 + (i + 1) % n)
	for i in n + 1:
		_cols.append(col)

static func _build() -> void:
	_fan_c(Vector2(0.0, -2.0), HOOD, WitchArt.ROBE)
	_fan_c(Vector2(0.0, -1.0), INNER, NIGHT)
	_fan_c(Vector2(7.0, 2.0), MUZZLE, BoneArt.BONE)
	# orbita vuota e narice
	var orb := []
	for i in 12:
		var a := TAU * float(i) / 12.0
		orb.append([5.4 + cos(a) * 3.1, -0.8 + sin(a) * 3.5])
	_fan_c(Vector2(5.4, -0.8), orb, HOLE)
	var base := _pts.size()
	_pts.append(Vector2(10.6, 1.6))
	_pts.append(Vector2(12.3, 4.7))
	_pts.append(Vector2(9.2, 4.4))
	_idx.append(base)
	_idx.append(base + 1)
	_idx.append(base + 2)
	for i in 3:
		_cols.append(HOLE)
	# carne in decomposizione sopra e dietro la guancia (ombra e luce)
	_fan_c(Vector2(0.5, -4.0), FLESH_PTS, FLESH_SH)
	_fan_c(Vector2(0.5, -4.2), FLESH_PTS, FLESH, 0.9, Vector2(0.2, -0.4))

# ventaglio dinamico (mandibola e bocca)
static func _poly(ci: CanvasItem, c: Vector2, pts: Array, col: Color) -> void:
	var n := pts.size()
	for i in n:
		WitchArt.tri(ci, c, P(pts[i][0], pts[i][1]), P(pts[(i + 1) % n][0], pts[(i + 1) % n][1]), col, col, col)

# prepara posizione, direzione e inclinazione della testa (serve anche a WitchGlow)
static func setup(v: WitchView) -> void:
	hd = v.Lc(v.head)
	f = v.fv
	rot = v.lean * 0.45 * f
	var cs := cos(rot)
	var sn := sin(rot)
	xf = Transform2D(Vector2(f * cs, f * sn), Vector2(-sn, cs), hd)

static func mouth_pos() -> Vector2:
	return P(9.0, 8.5)

static func eye_pos() -> Vector2:
	return P(5.4, -0.8)

static func draw(v: WitchView, o: Vector2, ci: CanvasItem) -> void:
	setup(v)
	if _pts.is_empty():
		_build()
	var jo := v.jaw_open
	# vertebre scoperte e colletto strappato
	var nk := v.Lc(v.neck)
	var nk0 := P(-2.0, 12.0)
	for i in 3:
		var p := nk0.lerp(nk, float(i) / 2.0)
		ci.draw_circle(p, 2.5, BoneArt.BONE_SH)
		ci.draw_circle(p + Vector2(0.8 * f, -0.4), 1.6, BoneArt.BONE)
	# parti fisse: cappuccio, interno buio, muso, orbita, narice, carne: una sola chiamata
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _idx, xf * _pts, _cols)
	ci.draw_polyline(PackedVector2Array([P(3.0, 5.5), P(5.0, 3.4), P(6.2, 6.2)]), BoneArt.BONE_SH, 1.0)
	# mandibola, appesa e un poco aperta
	var jaw := [[2.5, 7.5 + jo * 0.3], [9.5, 7.8 + jo * 0.5], [10.2, 10.5 + jo], [7.0, 13.5 + jo], [2.0, 13.0 + jo], [0.5, 10.0 + jo * 0.6]]
	_poly(ci, P(5.0, 10.0 + jo * 0.6), jaw, BoneArt.BONE_SH)
	# bocca scura e denti
	_poly(ci, P(7.0, 8.4 + jo * 0.3), [[3.2, 7.6], [10.4, 7.8], [10.2, 9.2 + jo], [3.4, 8.8 + jo]], HOLE)
	var up := PackedVector2Array()
	var lo := PackedVector2Array()
	for k in 5:
		var x := 5.6 + float(k) * 1.45
		up.append(P(x, 7.0))
		up.append(P(x, 8.9))
		lo.append(P(x + 0.2, 8.5 + jo))
		lo.append(P(x + 0.2, 10.0 + jo))
	ci.draw_multiline(up, BoneArt.BONE_HI, 1.1)
	ci.draw_multiline(lo, BoneArt.BONE_HI, 1.0)
	# vene e punti di sutura
	for vn in _veins:
		ci.draw_polyline(xf * (vn as PackedVector2Array), VEIN, 0.95)
	ci.draw_multiline(xf * _thread, THREAD, 0.9)
	# orlo anteriore del cappuccio e brandelli
	var edge := xf * _edge
	ci.draw_polyline(edge, WitchArt.ROBE, 5.0)
	ci.draw_polyline(edge, WitchArt.ROBE_HI, 1.3)
	WitchArt.tri(ci, P(12.6, 5.0), P(14.2, 12.0), P(10.6, 9.0), WitchArt.ROBE, WitchArt.ROBE, WitchArt.ROBE)
	# punta del cappuccio che ricade all'indietro (catena)
	var tp := PackedVector2Array([P(-2.0, -21.0), v.hood_tip.pts[1] - o, v.hood_tip.pts[2] - o])
	U.ribbon(ci, tp, 12.0, 0.0, WitchArt.ROBE, WitchArt.ROBE_HI)
	# fascia di stoffa sul cappuccio: un nodo d'osso
	ci.draw_line(P(-10.0, -12.0), P(8.0, -17.5), WitchArt.WRAP.darkened(0.25), 2.2)
	ci.draw_circle(P(8.2, -17.2), 2.0, BoneArt.BONE)
