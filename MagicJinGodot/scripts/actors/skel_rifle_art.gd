class_name SkelRifleArt
extends RefCounted
# Disegno del fuciliere: tricorno, cinghie, fucile a pietra focaia con baionetta, raggio rosso e lampo alla bocca.

const WOOD := Color(0.33, 0.20, 0.11)
const WOOD_HI := Color(0.58, 0.38, 0.20)
const BARREL := Color(0.30, 0.31, 0.38)
const BARREL_HI := Color(0.66, 0.70, 0.82)
const BRASS := Color(0.70, 0.55, 0.20)
const FELT := Color(0.07, 0.07, 0.10)
const BELT := Color(0.74, 0.70, 0.54)

# tricorno nero con trecce dorate, coccarda sbiadita e una piuma spelacchiata
static func hat(v: SkelView, sk: Vector2, fl: float) -> void:
	var f := v.fv * v.s
	var rot := v.head_tilt * f
	var cs := cos(rot)
	var sn := sin(rot)
	var P := func(x: float, y: float) -> Vector2:
		return sk + Vector2((x * f) * cs - y * sn, (x * f) * sn + y * cs)
	var felt := BoneArt.tint(FELT, fl)
	var edge := BoneArt.tint(Color(0.22, 0.22, 0.30), fl)
	# tesa a barchetta con le punte rialzate
	BoneArt.quad(v, P.call(-20.0, -10.5), P.call(0.0, -13.0), P.call(0.0, -6.2), P.call(-13.0, -6.6), felt)
	BoneArt.quad(v, P.call(0.0, -13.0), P.call(21.0, -9.5), P.call(14.0, -5.8), P.call(0.0, -6.2), felt)
	v.draw_polyline(PackedVector2Array([P.call(-20.0, -10.5), P.call(0.0, -13.0), P.call(21.0, -9.5)]), edge, 1.3 * v.s)
	v.draw_line(P.call(-13.0, -6.6), P.call(14.0, -5.8), Color(0.02, 0.02, 0.03), 1.6 * v.s)
	# calotta
	BoneArt.quad(v, P.call(-9.5, -8.5), P.call(-8.0, -19.0), P.call(8.5, -19.0), P.call(10.0, -8.5), felt)
	v.draw_line(P.call(-8.0, -19.0), P.call(8.5, -19.0), edge, 1.2 * v.s)
	v.draw_line(P.call(-9.5, -9.8), P.call(10.0, -9.8), BoneArt.tint(BRASS.darkened(0.2), fl), 1.6 * v.s)
	# coccarda e piuma
	var cc := P.call(3.0, -13.6) as Vector2
	v.draw_circle(cc, 3.0 * v.s, BoneArt.tint(Color(0.55, 0.07, 0.09), fl))
	v.draw_circle(cc, 1.2 * v.s, BoneArt.tint(BRASS, fl))
	var plume := PackedVector2Array([P.call(-4.0, -18.5), P.call(-13.0, -24.5), P.call(-22.0, -23.0), P.call(-28.0, -16.0)])
	v.draw_polyline(plume, BoneArt.tint(Color(0.30, 0.28, 0.26), fl), 4.0 * v.s)
	v.draw_polyline(plume, BoneArt.tint(Color(0.78, 0.76, 0.70), fl), 2.2 * v.s)

# bandoliera con le cartucce, cintura e giberna
static func belts(v: SkelView, fl: float) -> void:
	var a := v.Lc(v.sh_f + Vector2(-2.0, -3.0))
	var b := v.Lc(v.pelvis + Vector2(4.0, -6.0))
	v.draw_line(a, b, Color(0.28, 0.22, 0.15), 4.8 * v.s)
	v.draw_line(a, b, BoneArt.tint(BELT, fl), 3.2 * v.s)
	var nn := (b - a).normalized().orthogonal()
	for i in 6:
		var p := a.lerp(b, 0.16 + 0.13 * float(i))
		v.draw_line(p - nn * 2.6, p + nn * 2.6, Color(0.50, 0.40, 0.25), 1.6)
	v.draw_line(v.Lc(v.pelvis + Vector2(-8.0, -7.0)), v.Lc(v.pelvis + Vector2(8.0, -7.0)), Color(0.22, 0.14, 0.08), 3.4 * v.s)
	var pc := v.Lc(v.pelvis + Vector2(-8.0, -3.0))
	BoneArt.quad(v, pc + Vector2(-5.0, -4.0), pc + Vector2(5.0, -4.0), pc + Vector2(5.0, 7.0), pc + Vector2(-5.0, 7.0), Color(0.25, 0.16, 0.10))
	v.draw_line(pc + Vector2(-5.0, -1.0), pc + Vector2(5.0, -1.0), Color(0.10, 0.06, 0.04), 1.2)

# fucile a pietra focaia: calcio, canna, fascette d'ottone, cane, bacchetta e baionetta
static func musket(v: SkelView, fl: float) -> void:
	var a := v.weapon_ang
	var dl := Vector2.from_angle(a)
	var ul := Vector2(sin(a), -cos(a))                  # lato "alto" della canna
	var P := func(s: float, o: float) -> Vector2:
		return v.Lc(v.rb + dl * s + ul * o)
	var wood := BoneArt.tint(WOOD, fl)
	var steel := BoneArt.tint(BARREL, fl)
	# calcio e fusto: fascia fra bordo alto e basso
	var ss := [0.0, 10.0, 20.0, 30.0, 46.0]
	var top := [5.0, 5.4, 4.8, 3.6, 3.0]
	var bot := [-10.0, -8.5, -5.5, -3.6, -2.6]
	for i in 4:
		BoneArt.quad(v, P.call(ss[i], top[i]), P.call(ss[i + 1], top[i + 1]), P.call(ss[i + 1], bot[i + 1]), P.call(ss[i], bot[i]), wood)
	v.draw_line(P.call(1.0, 5.0), P.call(44.0, 3.0), BoneArt.tint(WOOD_HI, fl), 1.2 * v.s)
	v.draw_line(P.call(0.0, 5.0), P.call(0.0, -10.0), BoneArt.tint(BRASS, fl), 2.0 * v.s)
	# bacchetta sotto la canna
	v.draw_line(P.call(46.0, -3.6), P.call(92.0, -3.6), BoneArt.tint(WOOD_HI.darkened(0.25), fl), 1.6 * v.s)
	# canna
	BoneArt.quad(v, P.call(20.0, 3.4), P.call(98.0, 3.4), P.call(98.0, -0.6), P.call(20.0, -0.6), steel)
	v.draw_line(P.call(22.0, 2.4), P.call(97.0, 2.4), BoneArt.tint(BARREL_HI, fl), 1.1 * v.s)
	BoneArt.quad(v, P.call(94.0, 4.2), P.call(98.0, 4.2), P.call(98.0, -1.4), P.call(94.0, -1.4), steel)
	for sb in [52.0, 74.0]:
		BoneArt.quad(v, P.call(sb, 4.4), P.call(sb + 3.0, 4.4), P.call(sb + 3.0, -4.2), P.call(sb, -4.2), BoneArt.tint(BRASS, fl))
	# piastra della luce, cane con la pietra e guardamano
	BoneArt.quad(v, P.call(19.0, 4.8), P.call(31.0, 4.8), P.call(30.0, -1.4), P.call(18.0, -1.4), BoneArt.tint(Color(0.46, 0.47, 0.56), fl))
	BoneArt.tri(v, P.call(26.0, 4.8), P.call(22.5, 11.5), P.call(29.5, 9.0), BoneArt.tint(Color(0.38, 0.38, 0.46), fl))
	v.draw_polyline(PackedVector2Array([P.call(15.0, -5.0), P.call(24.0, -10.0), P.call(33.0, -4.6)]), BoneArt.tint(BRASS, fl), 1.4 * v.s)
	# baionetta innestata sotto la bocca
	BoneArt.quad(v, P.call(86.0, -0.6), P.call(98.0, -0.6), P.call(98.0, -4.4), P.call(86.0, -4.4), steel)
	var blade := BoneArt.tint(Color(0.62, 0.64, 0.74), fl)
	BoneArt.tri(v, P.call(97.0, -0.8), P.call(97.0, -4.2), P.call(130.0, -2.6), blade)
	v.draw_line(P.call(99.0, -1.6), P.call(127.0, -2.6), BoneArt.tint(Color(0.92, 0.94, 1.0), fl), 1.0 * v.s)
	# bacchetta di carica in mano durante la ricarica
	if v.e.pose_state() == "reload":
		v.draw_line(v.Lc(v.hand_b), P.call(94.0, 5.4), BoneArt.tint(WOOD_HI, fl), 2.0 * v.s)
	# le mani sopra l'arma
	var dd := Vector2(v.weapon_dir.x * v.fv, v.weapon_dir.y)
	BoneArt.hand(v, v.Lc(v.hand_f), dd, 0.5, fl)
	BoneArt.hand(v, v.Lc(v.hand_b), dd, 0.4, fl)

# parti luminose: lampo alla bocca e raggio rosso della mira
static func glow(v: SkelView, ci: CanvasItem) -> void:
	var e := v.e
	var tex := U.glow_tex()
	if v.flash_t > 0.0:
		var k := v.flash_t / 0.09
		var d := v.flash_dir
		var m := v.flash_pos
		var len := 30.0 + 90.0 * k
		BoneArt.tri(ci, m + d.orthogonal() * 7.0 * k, m - d.orthogonal() * 7.0 * k, m + d * len, Color(2.4, 1.8, 0.9, 0.95 * k))
		for sg in [-1.0, 1.0]:
			var d2 := d.rotated(0.45 * sg)
			BoneArt.tri(ci, m + d2.orthogonal() * 4.0 * k, m - d2.orthogonal() * 4.0 * k, m + d2 * len * 0.55, Color(2.0, 1.2, 0.5, 0.8 * k))
		var r := 56.0 * (0.5 + 0.5 * k)
		ci.draw_texture_rect(tex, Rect2(m.x - r, m.y - r, r * 2.0, r * 2.0), false, Color(1.0, 0.6, 0.25, 0.75 * k))
	if v.laser_len <= 0.0 or e.pose_state() != "windup":
		return
	var al := clampf(e.state_prog() * 5.0, 0.0, 1.0)
	var col := Color(1.0, 0.1, 0.06)
	var w := 1.5
	var locked: bool = (e as Skeleton).aim_locked
	if locked:
		col = Color(1.0, 0.42, 0.3)                     # mira bloccata: raggio piu' spesso, caldo e lampeggiante
		w = 3.0
		al = 0.75 + 0.25 * sin(v.tt * 60.0)
	var d := Vector2(float(e.face) * cos(v.weapon_ang), sin(v.weapon_ang))
	var m := v.muzzle_world() - e.position
	var en := m + d * v.laser_len
	var pts := PackedVector2Array([m, en])
	ci.draw_polyline_colors(pts, PackedColorArray([Color(col.r, col.g, col.b, 0.16 * al), Color(col.r, col.g, col.b, 0.07 * al)]), w * 7.0)
	ci.draw_polyline_colors(pts, PackedColorArray([Color(col.r, col.g, col.b, 0.38 * al), Color(col.r, col.g, col.b, 0.18 * al)]), w * 3.0)
	ci.draw_polyline_colors(pts, PackedColorArray([Color(col.r * 1.7, col.g * 1.7, col.b * 1.7, 0.95 * al), Color(col.r * 1.7, col.g * 1.7, col.b * 1.7, 0.6 * al)]), w)
	var r2 := 16.0 + (8.0 if locked else 0.0)
	ci.draw_texture_rect(tex, Rect2(en.x - r2, en.y - r2, r2 * 2.0, r2 * 2.0), false, Color(col.r * 1.4, col.g * 1.4, col.b * 1.4, 0.7 * al))
	ci.draw_texture_rect(tex, Rect2(m.x - 6.0, m.y - 6.0, 12.0, 12.0), false, Color(2.0, 0.4, 0.3, al))
