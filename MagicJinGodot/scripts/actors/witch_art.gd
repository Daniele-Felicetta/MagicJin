class_name WitchArt
extends RefCounted
# Disegno vettoriale della necromante (parti solide, illuminate dalle luci 2D): mantello a brandelli, veste, mani e gambe
# d'osso, bastone con teschio. La testa e' in WitchHead. Si usa draw_primitive (nessuna triangolazione):
# i poligoni degenerati non causano errori.

const ROBE := Color(0.075, 0.062, 0.105)
const ROBE_HI := Color(0.17, 0.135, 0.25)
const LINING := Color(0.22, 0.10, 0.30, 0.95)
const EDGE := Color(0.46, 0.36, 0.66, 0.9)
const WRAP := Color(0.55, 0.50, 0.42)
const WOOD := Color(0.20, 0.13, 0.10)
const WOOD_HI := Color(0.42, 0.30, 0.22)
const BONE := Color(0.80, 0.76, 0.64)
const BONE_DK := Color(0.40, 0.37, 0.34)
const HOLE := Color(0.015, 0.008, 0.025)

static var _uv3 := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
static var _uv4 := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])

static func ellipse(c: Vector2, rx: float, ry: float, n: int = 20, rot: float = 0.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	var cs := cos(rot)
	var sn := sin(rot)
	for i in n:
		var a := TAU * float(i) / float(n)
		var x := cos(a) * rx
		var y := sin(a) * ry
		p.append(c + Vector2(x * cs - y * sn, x * sn + y * cs))
	return p

static func quad(c0: CanvasItem, a: Vector2, b: Vector2, c: Vector2, d: Vector2, ca: Color, cb: Color) -> void:
	c0.draw_primitive(PackedVector2Array([a, b, c, d]), PackedColorArray([ca, ca, cb, cb]), _uv4)

static func tri(c0: CanvasItem, a: Vector2, b: Vector2, c: Vector2, ca: Color, cb: Color, cc: Color) -> void:
	c0.draw_primitive(PackedVector2Array([a, b, c]), PackedColorArray([ca, cb, cc]), _uv3)

# poligono convesso a ventaglio con un colore
static func fan(c0: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	for i in range(1, pts.size() - 1):
		tri(c0, pts[0], pts[i], pts[i + 1], col, col, col)

# poligono "a stella" attorno a un centro (anche concavo)
static func fan_c(c0: CanvasItem, c: Vector2, pts: PackedVector2Array, col: Color) -> void:
	var n := pts.size()
	for i in n:
		tri(c0, c, pts[i], pts[(i + 1) % n], col, col, col)

static var ci: CanvasItem = null
static var ghost := false       # secondo passaggio additivo (spettro): solo le parti chiare, la stoffa scura non aggiunge niente

static func draw_solid(v: WitchView, canvas: CanvasItem = null) -> void:
	if v.w == null:
		return
	ci = canvas if canvas != null else v
	ghost = canvas != null
	var o := v.w.position
	if not ghost:
		_cloak(v, o)
	_hair(v, o)
	_arm_back(v)
	_leg(v, v.hip + Vector2(-3, 2), v.knee_b, v.foot_b, true)
	_leg(v, v.hip + Vector2(3, 2), v.knee_f, v.foot_f, false)
	_torso(v)
	if not ghost:
		_skirt(v, o)
	WitchHead.draw(v, o, ci)
	_staff(v, o)
	_arm_front(v)

# mantello a brandelli: fodera viola verso il fondo e frange irregolari
static func _cloak(v: WitchView, o: Vector2) -> void:
	var n := v.cloak.size()
	for i in n - 1:
		var a: Chain = v.cloak[i]
		var b: Chain = v.cloak[i + 1]
		for j in a.n - 1:
			var f0 := float(j) / float(a.n - 1)
			var f1 := float(j + 1) / float(a.n - 1)
			var c0 := ROBE.lerp(LINING, f0 * f0)
			var c1 := ROBE.lerp(LINING, f1 * f1)
			quad(ci, a.pts[j] - o, b.pts[j] - o, b.pts[j + 1] - o, a.pts[j + 1] - o, c0, c1)
	for i in n - 1:
		var a: Chain = v.cloak[i]
		var b: Chain = v.cloak[i + 1]
		var ea: Vector2 = a.pts[a.n - 1] - o
		var eb: Vector2 = b.pts[b.n - 1] - o
		var dir: Vector2 = ((a.pts[a.n - 1] - a.pts[a.n - 2]) + (b.pts[b.n - 1] - b.pts[b.n - 2])).normalized()
		var ln := 7.0 + fposmod(float(i) * 7.31, 1.0) * 9.0
		tri(ci, ea, (ea + eb) * 0.5 + dir * ln, eb, LINING, Color(LINING.r, LINING.g, LINING.b, 0.0), LINING)
	var tail := PackedVector2Array()
	for i in n:
		tail.append(v.cloak[i].pts[v.cloak[i].n - 1] - o)
	ci.draw_polyline(tail, EDGE, 1.4)

# ciocche sottili e grigie che sfuggono dal cappuccio
static func _hair(v: WitchView, o: Vector2) -> void:
	for i in v.hair.size():
		var c: Chain = v.hair[i]
		var pts := PackedVector2Array()
		for p in c.pts:
			pts.append(p - o)
		U.ribbon(ci, pts, 2.4 - i * 0.5, 0.3, Color(0.66, 0.64, 0.7, 0.85), Color(0.4, 0.38, 0.5, 0.0))

# mano scheletrica: palmo e quattro dita ricurve attorno al bastone
static func _bone_hand(h: Vector2, d: Vector2, col: Color) -> void:
	var n := d.orthogonal()
	ci.draw_circle(h, 2.7, col)
	for i in 4:
		var off := (float(i) - 1.5) * 1.5
		var a := h + n * off + d * 1.5
		var b := a + d * 4.4
		var c := b + d.rotated(0.95 * (1.0 if i % 2 == 0 else 1.15)) * 3.2
		ci.draw_line(a, b, col, 1.5)
		ci.draw_line(b, c, col, 1.3)
		ci.draw_circle(b, 0.9, col.lightened(0.15))

static func _arm_back(v: WitchView) -> void:
	var s := v.Lc(v.sh_b)
	var e := v.Lc(v.elb_b)
	var h := v.Lc(v.hand_b)
	BoneArt.bone(ci, s, e, 4.2, 0.0, BONE_DK)
	BoneArt.bone(ci, e, h, 3.5, 0.0, BONE_DK)
	var d := h - e
	_bone_hand(h, d.normalized() if d.length() > 0.1 else Vector2.RIGHT, BONE_DK)
	if not ghost:
		U.ribbon(ci, PackedVector2Array([s + Vector2(0, -2), s.lerp(e, 0.55)]), 10.0, 6.0, ROBE.darkened(0.2), ROBE.darkened(0.2))

static func _arm_front(v: WitchView) -> void:
	var s := v.Lc(v.sh_f)
	var e := v.Lc(v.elb_f)
	var h := v.Lc(v.hand_f)
	var col := ROBE_HI.lerp(ROBE, 0.4)
	var d := h - e
	var ln := d.length()
	var dir := d / ln if ln > 0.1 else Vector2.RIGHT
	if not ghost:
		U.ribbon(ci, PackedVector2Array([s, e]), 9.0, 8.0, col, col)
		var nrm := dir.orthogonal()
		var tip := h - dir * 3.0
		# manica a campana con polsino frastagliato
		quad(ci, e + nrm * 3.8, e - nrm * 3.8, tip - nrm * 7.0, tip + nrm * 7.0, col, col)
		for k in 3:
			var u := -1.0 + float(k)
			tri(ci, tip + nrm * (u * 4.6 - 2.3), tip + nrm * (u * 4.6 + 2.3), tip + dir * (5.0 + float(k % 2) * 3.0) + nrm * u * 4.4, ROBE, ROBE, ROBE)
		ci.draw_line(tip - nrm * 6.5, tip + nrm * 6.5, WRAP.darkened(0.15), 1.8)
	_bone_hand(h, dir, BONE)

static func _leg(v: WitchView, hp: Vector2, kn: Vector2, ft: Vector2, back: bool) -> void:
	var col := BONE_DK if back else BONE.darkened(0.12)
	var h := v.Lc(hp)
	var k := v.Lc(kn)
	var f := v.Lc(ft)
	if not ghost:
		U.ribbon(ci, PackedVector2Array([h, k]), 8.0, 6.5, ROBE, ROBE)
	BoneArt.bone(ci, k, f, 4.4, 0.0, col)
	var fv := v.fv
	quad(ci, f + Vector2(-2.0 * fv, -4.0), f + Vector2(4.0 * fv, -3.0), f + Vector2(11.0 * fv, 0.5), f + Vector2(-3.0 * fv, 1.0), col, col)
	if not ghost:
		for i in 3:
			ci.draw_line(f + Vector2((5.0 + float(i) * 2.2) * fv, -1.0), f + Vector2((5.0 + float(i) * 2.2) * fv, 0.8), ROBE, 0.8)

# veste a brandelli: petto strappato che mostra le costole, cintura di corda con un piccolo teschio
static func _torso(v: WitchView) -> void:
	var c := v.Lc(v.chest)
	var h := v.Lc(v.hip)
	var up := (c - h).normalized()
	var side := Vector2(up.y, -up.x) * v.fv
	var mid := c.lerp(h, 0.45) + side * 1.2
	if not ghost:
		quad(ci, c + side * -6.5 + up * 3.0, c + side * 6.5 + up * 3.0, h + side * 7.0, h - side * 7.0, ROBE_HI.lerp(ROBE, 0.35), ROBE.darkened(0.25))
		# strappo sul petto: cavita' scura e costole
		var tear := PackedVector2Array()
		for k in 9:
			var a := TAU * float(k) / 9.0
			var r := 1.0 + 0.28 * (1.0 if k % 2 == 0 else -1.0)
			tear.append(mid + side * cos(a) * 4.3 * r + up * sin(a) * 9.5 * r)
		fan_c(ci, mid, tear, HOLE)
	for i in 3:
		var yy := (float(i) - 1.0) * 4.6
		ci.draw_line(mid + up * yy - side * 3.4, mid + up * (yy - 1.2) + side * 3.6, BONE, 1.7)
	ci.draw_line(mid - up * 8.0 - side * 1.2, mid + up * 8.0 - side * 1.2, BONE_DK, 1.6)
	# bende di lino sporco sul petto
	ci.draw_line(c + side * -6.0 - up * 1.0, mid + side * 6.8 + up * 10.5, WRAP.darkened(0.3), 2.0)
	ci.draw_line(c + side * 6.0 - up * 5.0, h + side * -5.0 + up * 8.0, WRAP.darkened(0.35), 1.6)
	# cintura di corda e teschietto
	ci.draw_line(h + side * 7.0, h - side * 7.0, WRAP.darkened(0.2), 2.6)
	var sk := h + side * 2.5 + Vector2(0.0, 4.0)
	ci.draw_circle(sk, 3.1, BONE)
	ci.draw_circle(sk + Vector2(-0.9, -0.3), 0.8, HOLE)
	ci.draw_circle(sk + Vector2(0.9, -0.3), 0.8, HOLE)
	# colletto: spalle a brandelli
	if ghost:
		return
	var n := v.Lc(v.neck)
	quad(ci, c + side * -6.5 + up * 3.0, c + side * 6.5 + up * 3.0, n + side * 6.5 + Vector2(2.0 * v.fv, 0.0), n + side * -6.0, ROBE, ROBE_HI)
	for k in 3:
		var u := float(k) - 1.0
		tri(ci, c + side * (u * 5.5 - 2.5) + up * 3.0, c + side * (u * 5.5 + 2.5) + up * 3.0, c + side * u * 5.0 - up * (5.0 + float(k % 2) * 3.0), ROBE_HI, ROBE_HI, ROBE)

static func _skirt(v: WitchView, o: Vector2) -> void:
	var m := v.skirt.size()
	var mid_c := ROBE.lerp(LINING, 0.35)
	var low := Color(LINING.r, LINING.g, LINING.b, 0.9)
	var clear := Color(low.r, low.g, low.b, 0.0)
	for i in m - 1:
		var a: Chain = v.skirt[i]
		var b: Chain = v.skirt[i + 1]
		quad(ci, a.pts[0] - o, b.pts[0] - o, b.pts[1] - o, a.pts[1] - o, ROBE, mid_c)
		quad(ci, a.pts[1] - o, b.pts[1] - o, b.pts[2] - o, a.pts[2] - o, mid_c, low)
		var pa := a.pts[2] - o
		var pb := b.pts[2] - o
		var ln := 5.0 + float((i * 7) % 5) * 2.6 + (7.0 if i % 3 == 0 else 0.0)
		tri(ci, pa, (pa + pb) * 0.5 + Vector2(0, ln), pb, low, clear, low)
	var hem := PackedVector2Array()
	for i in m:
		hem.append(v.skirt[i].pts[2] - o)
	ci.draw_polyline(hem, Color(EDGE.r, EDGE.g, EDGE.b, 0.5), 1.3)

static func _skull_staff(v: WitchView, t: Vector2, dir: Vector2) -> void:
	var nrm := dir.orthogonal()
	if nrm.x * v.fv < 0.0:
		nrm = -nrm
	var sc := t + dir * 3.0
	var P := func(u: float, w: float) -> Vector2:
		return sc + dir * u + nrm * w
	# corna ricurve, dietro al cranio
	for sgn in [-1.0, 1.0]:
		var hp := PackedVector2Array([P.call(2.0, sgn * 3.0), P.call(5.0, sgn * 7.0), P.call(8.5, sgn * 8.5), P.call(12.0, sgn * 7.0)])
		ci.draw_polyline(hp, BONE_DK if sgn < 0.0 else BONE, 2.6)
	ci.draw_circle(sc, 6.2, BONE)
	fan_c(ci, P.call(-1.5, 4.5), PackedVector2Array([P.call(1.0, 3.0), P.call(-1.0, 8.2), P.call(-5.2, 7.2), P.call(-4.5, 2.8)]), BONE)
	ci.draw_circle(P.call(1.2, 3.0), 2.0, HOLE)
	ci.draw_line(P.call(-5.0, 3.2), P.call(-5.0, 7.0), BoneArt.BONE_HI, 1.0)
	fan_c(ci, P.call(-6.0, 2.0), PackedVector2Array([P.call(-3.5, 2.0), P.call(-9.0, 5.5), P.call(-8.5, 0.5), P.call(-4.0, -2.0)]), BONE_DK)

static func _staff(v: WitchView, o: Vector2) -> void:
	var b := v.Lc(v.staff_butt)
	var t := v.Lc(v.staff_tip)
	var dir := (t - b).normalized()
	var nrm := dir.orthogonal()
	if not ghost:
		quad(ci, b + nrm * 2.4, b - nrm * 2.4, t - nrm * 3.0, t + nrm * 3.0, WOOD, WOOD)
		ci.draw_line(b + nrm * 0.8, t + nrm * 1.0, WOOD_HI, 1.0)
		for k in 5:
			var p := b.lerp(t, 0.15 + k * 0.17)
			ci.draw_line(p - nrm * 3.2, p + nrm * 3.2, WOOD.darkened(0.35), 1.6)
	# fasce di lino vicino all'impugnatura
	var g := v.Lc(v.grip)
	ci.draw_line(g - nrm * 3.0 - dir * 3.0, g + nrm * 3.0 - dir * 1.0, WRAP.darkened(0.2), 1.8)
	ci.draw_line(g - nrm * 3.0 + dir * 4.0, g + nrm * 3.0 + dir * 6.0, WRAP.darkened(0.2), 1.8)
	_skull_staff(v, t, dir)
	# artigli d'osso che reggono l'orbe sopra il teschio
	for ai in 3:
		var a: float = float(ai - 1)
		var pts := PackedVector2Array()
		for s in 5:
			var u := float(s) / 4.0
			var ang: float = dir.angle() + a * (0.75 - u * 0.3)
			pts.append(t + dir * 8.0 + Vector2.from_angle(ang) * (2.0 + u * 11.0))
		ci.draw_polyline(pts, BONE, 2.0 - absf(a) * 0.3)
	var pc := PackedVector2Array()
	for p in v.charm.pts:
		pc.append(p - o)
	ci.draw_polyline(pc, WRAP.darkened(0.3), 1.0)
	var ce: Vector2 = pc[pc.size() - 1]
	ci.draw_circle(ce, 2.9, BONE)
	ci.draw_circle(ce + Vector2(-0.8, -0.2), 0.7, HOLE)
	ci.draw_circle(ce + Vector2(0.8, -0.2), 0.7, HOLE)
