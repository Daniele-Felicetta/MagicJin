class_name PropArt
extends RefCounted
# Disegno statico degli elementi di scena (lapidi, croci, piattaforme, spuntoni, ossa, colonne...).
# Origine = punto di appoggio al suolo; y negativa verso l'alto.

const STONE := Color(0.40, 0.40, 0.50)
const STONE_DK := Color(0.16, 0.15, 0.22)
const STONE_HI := Color(0.62, 0.62, 0.78)
const MOSS := Color(0.16, 0.26, 0.17)
const IRONC := Color(0.22, 0.21, 0.28)

static func rng_for(seed_v: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_v
	return r

static func poly(ci: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	for i in range(1, pts.size() - 1):
		BoneArt.tri(ci, pts[0], pts[i], pts[i + 1], col)

static func poly_g(ci: CanvasItem, pts: PackedVector2Array, c_top: Color, c_bot: Color, y_top: float, y_bot: float) -> void:
	var cols := PackedColorArray()
	for p in pts:
		cols.append(c_top.lerp(c_bot, clampf((p.y - y_top) / (y_bot - y_top), 0.0, 1.0)))
	for i in range(1, pts.size() - 1):
		ci.draw_primitive(PackedVector2Array([pts[0], pts[i], pts[i + 1]]), PackedColorArray([cols[0], cols[i], cols[i + 1]]), BoneArt._uv3)

static func grave(ci: CanvasItem, v: int, seed_v: int) -> void:
	var r := rng_for(seed_v)
	var h := 64.0 + r.randf() * 34.0
	var w := 44.0 + r.randf() * 16.0
	var lean := (r.randf() - 0.5) * 0.18
	ci.draw_set_transform(Vector2.ZERO, lean, Vector2.ONE)
	if v % 3 == 0:        # lapide arrotondata
		var pts := PackedVector2Array([Vector2(-w / 2, 4), Vector2(-w / 2, -h * 0.7)])
		for i in 9:
			var a := PI + PI * float(i) / 8.0
			pts.append(Vector2(cos(a) * w / 2, -h * 0.7 + sin(a) * h * 0.3))
		pts.append(Vector2(w / 2, 4))
		poly_g(ci, pts, STONE_HI.darkened(0.15), STONE_DK, -h, 4.0)
		poly(ci, PackedVector2Array([Vector2(-w / 2, 4), Vector2(-w / 2, -h * 0.7), Vector2(-w / 2 + 9, -h * 0.72), Vector2(-w / 2 + 9, 4)]), STONE_DK)
		pts.append(pts[0])
		ci.draw_polyline(pts, STONE_DK.darkened(0.4), 2.0)
		ci.draw_line(Vector2(-w * 0.2, -h * 0.55), Vector2(w * 0.2, -h * 0.55), STONE_DK, 3.0)
		ci.draw_line(Vector2(0, -h * 0.68), Vector2(0, -h * 0.4), STONE_DK, 3.0)
		ci.draw_line(Vector2(-w * 0.18, -h * 0.58), Vector2(w * 0.18, -h * 0.58), STONE_HI, 1.0)
	elif v % 3 == 1:      # croce celtica
		BoneArt.quad(ci, Vector2(-9, 4), Vector2(9, 4), Vector2(8, -h), Vector2(-8, -h), STONE)
		BoneArt.quad(ci, Vector2(-w * 0.55, -h * 0.7), Vector2(w * 0.55, -h * 0.7), Vector2(w * 0.55, -h * 0.7 + 14), Vector2(-w * 0.55, -h * 0.7 + 14), STONE)
		ci.draw_arc(Vector2(0, -h * 0.7 + 7), 14.0, 0, TAU, 16, STONE_DK, 3.0)
		ci.draw_line(Vector2(-8, 4), Vector2(-8, -h), STONE_DK, 3.0)
	else:                  # lapide spezzata
		poly_g(ci, PackedVector2Array([Vector2(-w / 2, 4), Vector2(-w / 2, -h * 0.55), Vector2(-w * 0.1, -h * 0.75), Vector2(w * 0.1, -h * 0.5), Vector2(w / 2, -h * 0.62), Vector2(w / 2, 4)]), STONE_HI.darkened(0.15), STONE_DK, -h, 4.0)
		ci.draw_line(Vector2(-w * 0.1, -h * 0.75), Vector2(w * 0.1, -h * 0.5), STONE_DK, 2.0)
	ci.draw_rect(Rect2(-w * 0.6, -2, w * 1.2, 8), Color(0.07, 0.06, 0.09))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# muschio alla base
	for i in 5:
		ci.draw_circle(Vector2(-w * 0.5 + i * w * 0.25, -1), 4.0 + r.randf() * 3.0, MOSS)

static func dead_tree(ci: CanvasItem, seed_v: int, h: float) -> void:
	var r := rng_for(seed_v)
	var col := Color(0.075, 0.065, 0.09)
	var lean := (r.randf() - 0.5) * 0.2
	var bw := h * 0.04
	var top := Vector2(sin(lean), -cos(lean)) * h * 0.45
	BoneArt.quad(ci, Vector2(-bw * 1.6, 6), Vector2(bw * 1.6, 6), top + Vector2(bw * 0.5, 0), top - Vector2(bw * 0.5, 0), col)
	_branch(ci, r, top, -PI / 2 + lean, h * 0.3, bw * 0.9, 5, col)
	for i in 3:
		var s := -1.0 if i % 2 == 0 else 1.0
		_branch(ci, r, top * r.randf_range(0.35, 0.85), -PI / 2 + s * r.randf_range(0.8, 1.3), h * r.randf_range(0.15, 0.28), bw * 0.6, 4, col)
	# radici
	for s in [-1.0, 1.0]:
		ci.draw_line(Vector2(s * bw, 0), Vector2(s * bw * 4.0, 8), col, bw * 0.8)

static func _branch(ci: CanvasItem, r: RandomNumberGenerator, pos: Vector2, ang: float, ln: float, w: float, depth: int, col: Color) -> void:
	var e := pos + Vector2(cos(ang), sin(ang)) * ln
	ci.draw_line(pos, e, col, maxf(w, 1.4), false)
	if depth <= 0 or ln < 9.0:
		return
	var n := 2 + (1 if r.randf() < 0.4 else 0)
	for i in n:
		_branch(ci, r, e, ang + r.randf_range(-0.55, 0.55) + (float(i) - (n - 1) * 0.5) * 0.45, ln * r.randf_range(0.6, 0.8), w * 0.66, depth - 1, col)

static func fence(ci: CanvasItem, tiles: int) -> void:
	var w := tiles * 64.0
	var x0 := -w * 0.5
	ci.draw_line(Vector2(x0, -22), Vector2(x0 + w, -22), IRONC, 4.0)
	ci.draw_line(Vector2(x0, -70), Vector2(x0 + w, -70), IRONC, 4.0)
	var n := tiles * 4
	for i in n + 1:
		var x := x0 + w * float(i) / float(n)
		var tall := 1.0 if i % 4 != 0 else 1.25
		ci.draw_line(Vector2(x, 2), Vector2(x, -88 * tall), IRONC, 4.0)
		BoneArt.tri(ci, Vector2(x - 5, -86 * tall), Vector2(x + 5, -86 * tall), Vector2(x, -104 * tall), IRONC)
		ci.draw_line(Vector2(x - 1.5, -4), Vector2(x - 1.5, -84 * tall), Color(0.45, 0.44, 0.55), 1.0)

static func pillar(ci: CanvasItem, h: float, w: float) -> void:
	BoneArt.quad(ci, Vector2(-w * 0.62, 0), Vector2(w * 0.62, 0), Vector2(w * 0.55, -26), Vector2(-w * 0.55, -26), STONE_DK)
	BoneArt.quad(ci, Vector2(-w * 0.5, -26), Vector2(w * 0.5, -26), Vector2(w * 0.42, -h + 34), Vector2(-w * 0.42, -h + 34), STONE)
	BoneArt.quad(ci, Vector2(-w * 0.5, -26), Vector2(-w * 0.18, -26), Vector2(-w * 0.16, -h + 34), Vector2(-w * 0.42, -h + 34), STONE_DK)
	for k in 6:
		var x := -w * 0.3 + k * w * 0.12
		ci.draw_line(Vector2(x, -30), Vector2(x * 0.9, -h + 38), Color(0.14, 0.13, 0.2, 0.7), 1.2)
	BoneArt.quad(ci, Vector2(-w * 0.62, -h + 34), Vector2(w * 0.62, -h + 34), Vector2(w * 0.7, -h + 12), Vector2(-w * 0.7, -h + 12), STONE_DK)
	BoneArt.quad(ci, Vector2(-w * 0.7, -h + 12), Vector2(w * 0.7, -h + 12), Vector2(w * 0.82, -h), Vector2(-w * 0.82, -h), STONE)

static func bone_pile(ci: CanvasItem, seed_v: int) -> void:
	var r := rng_for(seed_v)
	for i in 7:
		var x := -30.0 + r.randf() * 60.0
		var y := -r.randf() * 14.0
		var a := r.randf() * PI
		var l := 14.0 + r.randf() * 14.0
		BoneArt.bone(ci, Vector2(x, y) - Vector2(cos(a), sin(a)) * l * 0.5, Vector2(x, y) + Vector2(cos(a), sin(a)) * l * 0.5, 4.0)
	for i in 2:
		BoneArt.skull(ci, Vector2(-14.0 + i * 30.0 + r.randf() * 6.0, -12.0 - r.randf() * 4.0), 1.0 if i == 0 else -1.0, 0.2, (r.randf() - 0.5) * 0.8)

static func mini_skull(ci: CanvasItem, p: Vector2, sz: float, shade: float, rot: float) -> void:
	var c := Color(0.62, 0.57, 0.46) * shade
	c.a = 1.0
	var dk := Color(0.02, 0.015, 0.025)
	ci.draw_set_transform(p, rot, Vector2.ONE)
	ci.draw_circle(Vector2(0, -sz * 0.12), sz * 0.5, c)
	BoneArt.quad(ci, Vector2(-sz * 0.3, sz * 0.1), Vector2(sz * 0.3, sz * 0.1), Vector2(sz * 0.24, sz * 0.5), Vector2(-sz * 0.24, sz * 0.5), c * 0.85)
	ci.draw_circle(Vector2(-sz * 0.19, -sz * 0.08), sz * 0.14, dk)
	ci.draw_circle(Vector2(sz * 0.19, -sz * 0.08), sz * 0.14, dk)
	BoneArt.tri(ci, Vector2(0, sz * 0.02), Vector2(-sz * 0.06, sz * 0.16), Vector2(sz * 0.06, sz * 0.16), dk)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func skull_wall(ci: CanvasItem, seed_v: int, w: float, h: float) -> void:
	# mosaico di teschi incastrato nel muro: sfondo scuro e profilo superiore irregolare
	var r := rng_for(seed_v)
	var sp := 26.0
	var cols := int(w / sp)
	var rows := int(h / (sp * 0.86))
	var tops: Array = []
	for i in cols:
		tops.append(rows - r.randi_range(0, maxi(rows / 4, 1)))
	for i in cols:
		var x0 := -w * 0.5 + float(i) * sp
		ci.draw_rect(Rect2(x0, -float(tops[i]) * sp * 0.86 - 4.0, sp + 1.0, float(tops[i]) * sp * 0.86 + 6.0), Color(0.03, 0.025, 0.04))
	for j in rows:
		for i in cols:
			if j >= int(tops[i]):
				continue
			var x := -w * 0.5 + (float(i) + 0.5 + (0.5 if j % 2 == 1 else 0.0)) * sp
			if x > w * 0.5:
				continue
			var y := -(float(j) + 0.5) * sp * 0.86
			mini_skull(ci, Vector2(x, y), sp * (0.82 + r.randf() * 0.2), 0.55 + r.randf() * 0.45, (r.randf() - 0.5) * 0.7)

static func spikes(ci: CanvasItem, tiles: int, seed_v: int) -> void:
	var r := rng_for(seed_v)
	var w := tiles * 64.0
	BoneArt.quad(ci, Vector2(0, 0), Vector2(w, 0), Vector2(w, -10), Vector2(0, -10), Color(0.1, 0.09, 0.13))
	var n := tiles * 5
	for i in n:
		var x := w * (float(i) + 0.5) / float(n)
		var h := 38.0 + r.randf() * 14.0
		var wd := 7.0
		BoneArt.tri(ci, Vector2(x - wd, -6), Vector2(x + wd, -6), Vector2(x + (r.randf() - 0.5) * 3.0, -h), Color(0.62, 0.62, 0.72))
		BoneArt.tri(ci, Vector2(x, -6), Vector2(x + wd, -6), Vector2(x + 1.0, -h), Color(0.34, 0.34, 0.44))
		ci.draw_line(Vector2(x - 2.0, -10), Vector2(x - 0.5, -h + 8), Color(0.9, 0.92, 1.0, 0.8), 1.0)
		if r.randf() < 0.45:
			ci.draw_line(Vector2(x, -h + 5), Vector2(x + 1.0, -h * 0.55), Color(0.5, 0.04, 0.07), 2.4)

static func platform(ci: CanvasItem, tiles: int, zone: int, seed_v: int) -> void:
	var r := rng_for(seed_v)
	var w := tiles * 64.0
	var top := Color(0.32, 0.3, 0.38) if zone != 1 else Color(0.36, 0.25, 0.17)
	if zone == 2:
		top = Color(0.6, 0.56, 0.46)
	elif zone == 3:
		top = Color(0.2, 0.18, 0.3)
	var side := top.darkened(0.45)
	BoneArt.quad(ci, Vector2(0, 0), Vector2(w, 0), Vector2(w, 26), Vector2(0, 26), top)
	BoneArt.quad(ci, Vector2(0, 14), Vector2(w, 14), Vector2(w, 26), Vector2(0, 26), side)
	ci.draw_line(Vector2(0, 1), Vector2(w, 1), top.lightened(0.35), 2.0)
	ci.draw_line(Vector2(0, 25), Vector2(w, 25), side.darkened(0.5), 2.0)
	for i in tiles * 2:
		var x := (float(i) + 0.5) * 32.0
		ci.draw_line(Vector2(x - 16, 3), Vector2(x - 16, 24), side.darkened(0.3), 1.6)
	for i in 3:
		ci.draw_line(Vector2(r.randf() * w, 4), Vector2(r.randf() * w, 22), side.darkened(0.5), 1.4)
	# staffe di ferro e catene
	for x in [6.0, w - 6.0]:
		BoneArt.quad(ci, Vector2(x - 4, 0), Vector2(x + 4, 0), Vector2(x + 4, 30), Vector2(x - 4, 30), IRONC)
	if zone == 1 or zone == 2:
		for x in [10.0, w - 10.0]:
			for k in 6:
				ci.draw_circle(Vector2(x, -k * 14.0 - 4.0), 3.5, IRONC)
				ci.draw_arc(Vector2(x, -k * 14.0 - 4.0), 3.5, 0, TAU, 8, Color(0.4, 0.4, 0.5), 1.0)

static func arch(ci: CanvasItem, w: float, h: float) -> void:
	# ingresso della cripta: due pilastri e un arco a sesto acuto
	var t := 38.0
	BoneArt.quad(ci, Vector2(-w / 2 - t, 0), Vector2(-w / 2, 0), Vector2(-w / 2, -h), Vector2(-w / 2 - t, -h), STONE)
	BoneArt.quad(ci, Vector2(w / 2, 0), Vector2(w / 2 + t, 0), Vector2(w / 2 + t, -h), Vector2(w / 2, -h), STONE)
	BoneArt.quad(ci, Vector2(-w / 2 - t, 0), Vector2(-w / 2 - t + 12, 0), Vector2(-w / 2 - t + 12, -h), Vector2(-w / 2 - t, -h), STONE_DK)
	var pts_o := PackedVector2Array()
	var pts_i := PackedVector2Array()
	for i in 13:
		var a := PI * float(i) / 12.0
		pts_o.append(Vector2(-cos(a) * (w / 2 + t), -h - sin(a) * (w * 0.62)))
		pts_i.append(Vector2(-cos(a) * (w / 2), -h - sin(a) * (w * 0.5)))
	for i in 12:
		BoneArt.quad(ci, pts_o[i], pts_o[i + 1], pts_i[i + 1], pts_i[i], STONE if i % 2 == 0 else STONE.darkened(0.12))
	ci.draw_polyline(pts_o, STONE_HI, 2.0)
	BoneArt.skull(ci, Vector2(0, -h - w * 0.5 - 18.0), 1.0, 0.0, 0.0)
	BoneArt.quad(ci, Vector2(-w / 2 - t - 12, 0), Vector2(w / 2 + t + 12, 0), Vector2(w / 2 + t + 12, -14), Vector2(-w / 2 - t - 12, -14), STONE_DK)

static func torch(ci: CanvasItem, wall: bool) -> void:
	# supporto di ferro; la fiamma è nello strato emissivo
	if wall:
		BoneArt.quad(ci, Vector2(-4, 0), Vector2(4, 0), Vector2(3, -30), Vector2(-3, -30), IRONC)
		BoneArt.quad(ci, Vector2(-14, -30), Vector2(14, -30), Vector2(10, -42), Vector2(-10, -42), IRONC)
		ci.draw_line(Vector2(-10, -42), Vector2(10, -42), Color(0.45, 0.44, 0.55), 1.4)
		BoneArt.quad(ci, Vector2(-6, 18), Vector2(6, 18), Vector2(5, 0), Vector2(-5, 0), IRONC.darkened(0.3))
	else:
		BoneArt.quad(ci, Vector2(-3, 4), Vector2(3, 4), Vector2(2, -120), Vector2(-2, -120), IRONC)
		BoneArt.quad(ci, Vector2(-14, -118), Vector2(14, -118), Vector2(10, -132), Vector2(-10, -132), IRONC)
		BoneArt.quad(ci, Vector2(-14, 6), Vector2(14, 6), Vector2(8, -6), Vector2(-8, -6), IRONC)

static func brazier(ci: CanvasItem) -> void:
	BoneArt.quad(ci, Vector2(-5, 0), Vector2(5, 0), Vector2(3, -52), Vector2(-3, -52), IRONC)
	BoneArt.quad(ci, Vector2(-22, 2), Vector2(22, 2), Vector2(8, -8), Vector2(-8, -8), IRONC)
	BoneArt.quad(ci, Vector2(-26, -64), Vector2(26, -64), Vector2(14, -48), Vector2(-14, -48), IRONC.lightened(0.05))
	ci.draw_line(Vector2(-26, -64), Vector2(26, -64), Color(0.5, 0.48, 0.6), 2.0)

static func candles(ci: CanvasItem, seed_v: int) -> void:
	var r := rng_for(seed_v)
	for i in 4:
		var x := -20.0 + i * 13.0 + r.randf() * 5.0
		var h := 14.0 + r.randf() * 22.0
		BoneArt.quad(ci, Vector2(x - 3, 0), Vector2(x + 3, 0), Vector2(x + 3, -h), Vector2(x - 3, -h), Color(0.78, 0.74, 0.62))
		ci.draw_line(Vector2(x - 3, -h), Vector2(x + 3, -h), Color(0.95, 0.9, 0.78), 1.0)
		ci.draw_line(Vector2(x + 2, -h + 2), Vector2(x + 3, -2), Color(0.9, 0.85, 0.7), 2.0)
	BoneArt.quad(ci, Vector2(-26, 3), Vector2(24, 3), Vector2(24, -2), Vector2(-26, -2), Color(0.55, 0.52, 0.45))

static func crystal(ci: CanvasItem, seed_v: int, col: Color) -> void:
	var r := rng_for(seed_v)
	for i in 4:
		var x := -16.0 + i * 11.0 + r.randf() * 5.0
		var h := 26.0 + r.randf() * 36.0
		var w := 6.0 + r.randf() * 5.0
		var lean := (r.randf() - 0.5) * 0.5
		var tip := Vector2(x + sin(lean) * h, -cos(lean) * h)
		BoneArt.tri(ci, Vector2(x - w, 2), Vector2(x + w, 2), tip, col.darkened(0.4))
		BoneArt.tri(ci, Vector2(x, 2), Vector2(x + w, 2), tip, col)
		ci.draw_line(Vector2(x - w * 0.3, -2), tip, col.lightened(0.5), 1.0)

static func urn(ci: CanvasItem) -> void:
	var c := Color(0.27, 0.17, 0.14)
	poly(ci, PackedVector2Array([Vector2(-10, 0), Vector2(-17, -16), Vector2(-14, -34), Vector2(-7, -42), Vector2(7, -42), Vector2(14, -34), Vector2(17, -16), Vector2(10, 0)]), c)
	ci.draw_line(Vector2(-16, -22), Vector2(16, -22), c.lightened(0.25), 2.0)
	ci.draw_line(Vector2(-12, -34), Vector2(12, -34), c.darkened(0.3), 3.0)

static func chain(ci: CanvasItem, length: float, seed_v: int, ornament: bool = true) -> void:
	var r := rng_for(seed_v)
	var n := int(length / 11.0)
	for i in n:
		var y := i * 11.0
		ci.draw_arc(Vector2(sin(float(i) * 0.3) * 2.0, y), 4.5, 0, TAU, 8, Color(0.3, 0.3, 0.4), 2.0)
	if not ornament:
		return
	if r.randf() < 0.5:
		BoneArt.skull(ci, Vector2(0, length + 12.0), 1.0, 0.4, 0.2)
	else:
		ci.draw_arc(Vector2(0, length + 8.0), 10.0, 0, PI, 10, Color(0.34, 0.34, 0.44), 3.0)
		ci.draw_line(Vector2(-10, length + 8.0), Vector2(10, length + 8.0), Color(0.34, 0.34, 0.44), 3.0)

static func banner(ci: CanvasItem, h: float) -> void:
	var c := Color(0.2, 0.08, 0.3)
	ci.draw_line(Vector2(-26, 0), Vector2(26, 0), IRONC, 5.0)
	poly(ci, PackedVector2Array([Vector2(-22, 2), Vector2(22, 2), Vector2(24, h * 0.7), Vector2(14, h * 0.62), Vector2(8, h), Vector2(-2, h * 0.7), Vector2(-12, h * 0.95), Vector2(-24, h * 0.66)]), c)
	BoneArt.skull(ci, Vector2(0, h * 0.32), 1.0, 0.0, 0.0)
	ci.draw_line(Vector2(-22, 6), Vector2(22, 6), Color(0.62, 0.5, 0.8), 2.0)
