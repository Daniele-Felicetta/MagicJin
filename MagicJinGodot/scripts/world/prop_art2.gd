class_name PropArt2
extends RefCounted
# Altri elementi di scena: ragnatele, nicchie, costole giganti, trono, lampadario, sarcofago, lanterna.

const STONE := Color(0.30, 0.29, 0.37)
const STONE_DK := Color(0.14, 0.13, 0.2)
const STONE_HI := Color(0.5, 0.49, 0.62)
const IRONC := Color(0.22, 0.21, 0.28)
const BONEC := Color(0.62, 0.58, 0.48)

static func candle_list(seed_v: int) -> Array:
	var r := PropArt.rng_for(seed_v)
	var out: Array = []
	for i in 4:
		var x := -20.0 + i * 13.0 + r.randf() * 5.0
		var h := 14.0 + r.randf() * 22.0
		out.append(Vector2(x, -h))
	return out

static func cobweb(ci: CanvasItem, size: float, flip: float) -> void:
	# angolo in alto: origine nell'angolo, fili verso il basso e verso l'interno
	var c := Color(0.82, 0.84, 0.92, 0.34)
	var n := 6
	for i in n + 1:
		var a := PI * 0.5 * float(i) / float(n)
		ci.draw_line(Vector2.ZERO, Vector2(cos(a) * flip, sin(a)) * size, c, 1.0)
	for ring in 5:
		var rr := size * (0.22 + ring * 0.19)
		var pts := PackedVector2Array()
		for i in n + 1:
			var a := PI * 0.5 * float(i) / float(n)
			var sag := sin(float(i) / float(n) * PI) * rr * 0.1
			pts.append(Vector2(cos(a) * flip, sin(a)) * (rr - sag))
		ci.draw_polyline(pts, Color(c.r, c.g, c.b, c.a * 0.8), 1.0)

static func niche(ci: CanvasItem, w: float, h: float, seed_v: int) -> void:
	# nicchia ad arco a sesto acuto scavata nel muro, con un sarcofago o un teschio dentro
	var r := PropArt.rng_for(seed_v)
	var dark := Color(0.012, 0.01, 0.02)
	var frame := Color(0.17, 0.16, 0.24)
	var pts := PackedVector2Array([Vector2(-w / 2 - 10, 0), Vector2(-w / 2 - 10, -h)])
	for i in 11:
		var a := PI * float(i) / 10.0
		pts.append(Vector2(-cos(a) * (w / 2 + 10), -h - sin(a) * (w * 0.55 + 8)))
	pts.append(Vector2(w / 2 + 10, -h))
	pts.append(Vector2(w / 2 + 10, 0))
	PropArt.poly(ci, pts, frame)
	var inner := PackedVector2Array([Vector2(-w / 2, 0), Vector2(-w / 2, -h)])
	for i in 11:
		var a := PI * float(i) / 10.0
		inner.append(Vector2(-cos(a) * (w / 2), -h - sin(a) * (w * 0.55)))
	inner.append(Vector2(w / 2, -h))
	inner.append(Vector2(w / 2, 0))
	PropArt.poly(ci, inner, dark)
	ci.draw_polyline(inner, STONE_HI.darkened(0.3), 2.0)
	if r.randf() < 0.55:
		coffin(ci, w * 0.8, h * 0.28, 0.0)
	else:
		for i in 3:
			BoneArt.skull(ci, Vector2(-w * 0.25 + i * w * 0.25, -h * 0.35 - (i % 2) * 22.0), 1.0 if i != 1 else -1.0, 0.1, (r.randf() - 0.5) * 0.4)
		PropArt.bone_pile(ci, seed_v)

static func coffin(ci: CanvasItem, w: float, h: float, tilt: float) -> void:
	ci.draw_set_transform(Vector2.ZERO, tilt, Vector2.ONE)
	var c := Color(0.2, 0.12, 0.09)
	PropArt.poly(ci, PackedVector2Array([Vector2(-w / 2, 0), Vector2(-w / 2 - 8, -h * 0.55), Vector2(-w / 2 + 14, -h), Vector2(w / 2 - 14, -h), Vector2(w / 2 + 8, -h * 0.55), Vector2(w / 2, 0)]), c)
	ci.draw_line(Vector2(-w / 2 + 12, -h + 6), Vector2(w / 2 - 12, -h + 6), c.lightened(0.3), 2.0)
	ci.draw_line(Vector2(-w / 2 - 2, -h * 0.5), Vector2(w / 2 + 2, -h * 0.5), c.darkened(0.35), 2.0)
	for k in 3:
		ci.draw_circle(Vector2(-w * 0.3 + k * w * 0.3, -h * 0.5), 2.2, Color(0.5, 0.42, 0.3))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func ribs(ci: CanvasItem, h: float, w: float, _seed_v: int) -> void:
	# archi di costole giganti annidati: una navata di ossa
	var n := 5
	var tone := 0.55
	var c_sh := Color(BoneArt.BONE_SH.r * tone, BoneArt.BONE_SH.g * tone, BoneArt.BONE_SH.b * tone)
	var c_b := Color(BoneArt.BONE.r * tone, BoneArt.BONE.g * tone, BoneArt.BONE.b * tone)
	var c_hi := Color(BoneArt.BONE_HI.r * tone, BoneArt.BONE_HI.g * tone, BoneArt.BONE_HI.b * tone)
	for i in n:
		var k := float(i) / float(n - 1)
		var a := w * 0.5 * (1.0 - k * 0.5)
		var b := h * (1.0 - k * 0.34)
		var pts := PackedVector2Array()
		for j in 25:
			var t := PI * float(j) / 24.0
			pts.append(Vector2(-cos(t) * a, -pow(sin(t), 0.78) * b))
		var wd := 23.0 - k * 8.0
		ci.draw_polyline(pts, c_sh, wd + 4.0)
		ci.draw_polyline(pts, c_b, wd)
		ci.draw_polyline(pts, c_hi, 2.0)
		ci.draw_circle(pts[0], wd * 0.8, c_b)
		ci.draw_circle(pts[24], wd * 0.8, c_b)
	# colonna vertebrale al centro: vertebre che salgono verso la sommità
	for v in 9:
		var y := -float(v) * h * 0.1 - 10.0
		ci.draw_circle(Vector2(0, y), 9.0 - float(v) * 0.4, c_sh)
		ci.draw_circle(Vector2(0, y), 7.0 - float(v) * 0.4, c_b)

static func throne(ci: CanvasItem) -> void:
	var stone := Color(0.11, 0.1, 0.17)
	var hi := Color(0.3, 0.26, 0.42)
	var bn := Color(BoneArt.BONE.r * 0.5, BoneArt.BONE.g * 0.5, BoneArt.BONE.b * 0.5)
	# aureola di ossa dietro lo schienale
	var c0 := Vector2(0, -430)
	for i in 9:
		var a := PI * (1.08 + 0.84 * float(i) / 8.0)
		var dir := Vector2(cos(a), sin(a))
		var l := 150.0 + float(i % 2) * 70.0
		BoneArt.bone(ci, c0 + dir * 80.0, c0 + dir * (80.0 + l), 16.0, 0.0, bn)
	# gradini
	PropArt.poly(ci, PackedVector2Array([Vector2(-260, 0), Vector2(260, 0), Vector2(236, -34), Vector2(-236, -34)]), stone)
	PropArt.poly(ci, PackedVector2Array([Vector2(-210, -34), Vector2(210, -34), Vector2(190, -66), Vector2(-190, -66)]), stone.lightened(0.06))
	ci.draw_line(Vector2(-236, -34), Vector2(236, -34), hi, 2.0)
	ci.draw_line(Vector2(-190, -66), Vector2(190, -66), hi, 2.0)
	# schienale: lastra appuntita con pannello viola interno
	var back := PackedVector2Array([Vector2(-120, -66), Vector2(-134, -330), Vector2(-60, -430), Vector2(0, -520), Vector2(60, -430), Vector2(134, -330), Vector2(120, -66)])
	PropArt.poly_g(ci, back, stone.lightened(0.14), stone, -520.0, -66.0)
	back.append(back[0])
	ci.draw_polyline(back, hi, 3.0)
	PropArt.poly_g(ci, PackedVector2Array([Vector2(-84, -110), Vector2(-96, -320), Vector2(0, -440), Vector2(96, -320), Vector2(84, -110)]), Color(0.2, 0.08, 0.3), Color(0.08, 0.03, 0.14), -440.0, -110.0)
	# colonne di ossa ai lati con teschi
	for sd in 2:
		var side: float = -1.0 if sd == 0 else 1.0
		BoneArt.bone(ci, Vector2(side * 150.0, -66.0), Vector2(side * 150.0, -300.0), 30.0, 0.0, bn)
		BoneArt.bone(ci, Vector2(side * 150.0, -280.0), Vector2(side * 150.0, -380.0), 22.0, 0.0, bn)
		BoneArt.skull(ci, Vector2(side * 150.0, -404.0), side, 0.1, side * 0.2)
		PropArt.poly(ci, PackedVector2Array([Vector2(side * 96.0, -66.0), Vector2(side * 126.0, -66.0), Vector2(side * 126.0, -130.0), Vector2(side * 96.0, -130.0)]), stone.lightened(0.1))
		BoneArt.skull(ci, Vector2(side * 111.0, -148.0), side, 0.0, side * 0.1)
	# sedile
	PropArt.poly(ci, PackedVector2Array([Vector2(-96, -66), Vector2(96, -66), Vector2(88, -122), Vector2(-88, -122)]), Color(0.2, 0.06, 0.24))
	ci.draw_line(Vector2(-88, -122), Vector2(88, -122), Color(0.6, 0.34, 0.85), 2.0)
	BoneArt.skull(ci, Vector2(0, -500), 1.0, 0.0, 0.0)

static func chandelier(ci: CanvasItem, r: float) -> void:
	# lampadario di ferro e ossa appeso a una catena: origine = punto di attacco al soffitto
	for i in 20:
		ci.draw_arc(Vector2(sin(float(i) * 0.4) * 1.5, i * 12.0), 5.0, 0.0, TAU, 8, Color(0.3, 0.3, 0.4), 2.2)
	var y := 240.0
	ci.draw_arc(Vector2(0, y), r, 0.0, PI, 24, IRONC, 8.0)
	ci.draw_line(Vector2(-r, y), Vector2(r, y), IRONC, 6.0)
	ci.draw_line(Vector2(0, 232), Vector2(-r, y), IRONC, 3.0)
	ci.draw_line(Vector2(0, 232), Vector2(r, y), IRONC, 3.0)
	for k in 5:
		var x := -r + k * r * 0.5
		BoneArt.quad(ci, Vector2(x - 5, y), Vector2(x + 5, y), Vector2(x + 4, y - 18), Vector2(x - 4, y - 18), Color(0.7, 0.66, 0.55))
	BoneArt.skull(ci, Vector2(0, y + 22.0), 1.0, 0.3, 0.0)

static func lantern(ci: CanvasItem) -> void:
	# lanterna appesa: origine = punto di attacco alla catena (in alto)
	var col := Color(0.2, 0.2, 0.28)
	ci.draw_line(Vector2(0, 0), Vector2(0, 14), col, 3.0)
	PropArt.poly(ci, PackedVector2Array([Vector2(-14, 14), Vector2(14, 14), Vector2(8, 24), Vector2(-8, 24)]), col)
	ci.draw_line(Vector2(-14, 14), Vector2(-12, 56), col, 3.0)
	ci.draw_line(Vector2(14, 14), Vector2(12, 56), col, 3.0)
	ci.draw_line(Vector2(-12, 56), Vector2(12, 56), col, 4.0)
	PropArt.poly(ci, PackedVector2Array([Vector2(-12, 56), Vector2(12, 56), Vector2(6, 64), Vector2(-6, 64)]), col)

static func lamp_post(ci: CanvasItem) -> void:
	# lampione di ferro del cimitero: origine ai piedi
	var col := Color(0.18, 0.17, 0.23)
	BoneArt.quad(ci, Vector2(-9, 4), Vector2(9, 4), Vector2(5, -14), Vector2(-5, -14), col)
	BoneArt.quad(ci, Vector2(-3.5, -14), Vector2(3.5, -14), Vector2(2.5, -210), Vector2(-2.5, -210), col)
	ci.draw_arc(Vector2(24, -210), 24.0, PI, PI * 1.5, 8, col, 3.0)
	ci.draw_line(Vector2(0, -210), Vector2(24, -234), col, 3.0)
	ci.draw_line(Vector2(24, -234), Vector2(44, -226), col, 3.0)
	PropArt.poly(ci, PackedVector2Array([Vector2(32, -226), Vector2(56, -226), Vector2(50, -214), Vector2(38, -214)]), col)
	ci.draw_line(Vector2(32, -226), Vector2(35, -176), col, 2.5)
	ci.draw_line(Vector2(56, -226), Vector2(53, -176), col, 2.5)
	ci.draw_line(Vector2(35, -176), Vector2(53, -176), col, 3.0)
	PropArt.poly(ci, PackedVector2Array([Vector2(35, -176), Vector2(53, -176), Vector2(48, -168), Vector2(40, -168)]), col)
	PropArt.poly(ci, PackedVector2Array([Vector2(32, -226), Vector2(56, -226), Vector2(44, -240)]), col)
