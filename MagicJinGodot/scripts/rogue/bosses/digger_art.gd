class_name DiggerArt
extends RefCounted
# Corredo del Becchino: cappotto lacero, cappellaccio a tesa larga, pala da fossa e lanterna alla cintura.

const CLOTH := Color(0.085, 0.065, 0.075)
const WOODC := Color(0.35, 0.23, 0.12)
const IRON := Color(0.4, 0.42, 0.5)
const IRON_HI := Color(0.76, 0.8, 0.88)

# la schiena del cappotto, dietro le costole
static func back(v: SkelView, fl: float) -> void:
	var col := BoneArt.tint(CLOTH, fl)
	var a := v.Lc(v.sh_b + Vector2(-5.0, -4.0))
	var b := v.Lc(v.sh_f + Vector2(1.0, -3.0))
	var c := v.Lc(v.pelvis + Vector2(1.0, 14.0))
	var d := v.Lc(v.pelvis + Vector2(-19.0 + sin(v.tt * 2.3) * 2.0, 27.0))
	BoneArt.quad(v, a, b, c, d, col)
	BoneArt.tri(v, d, c, v.Lc(v.pelvis + Vector2(-8.0, 34.0 + sin(v.tt * 3.1) * 2.0)), col)
	v.draw_line(a, d, col.lightened(0.12), 1.4 * v.s)

static func hat(v: SkelView, sk: Vector2, fl: float) -> void:
	var s := v.s
	var f := v.fv
	var col := BoneArt.tint(CLOTH.lightened(0.03), fl)
	var band := BoneArt.tint(Color(0.36, 0.25, 0.1), fl)
	var at := func(x: float, y: float) -> Vector2: return sk + Vector2(x * f * s, y * s)
	BoneArt.quad(v, at.call(-21.0, -6.0), at.call(21.0, -8.0), at.call(17.0, -11.0), at.call(-19.0, -9.0), col)
	BoneArt.quad(v, at.call(-10.0, -9.0), at.call(11.0, -10.0), at.call(8.0, -23.0), at.call(-9.0, -25.0), col)
	BoneArt.tri(v, at.call(-9.0, -25.0), at.call(8.0, -23.0), at.call(-16.0, -29.0), col)
	v.draw_line(at.call(-10.0, -11.5), at.call(10.5, -12.5), band, 2.6 * s)
	v.draw_line(at.call(-21.0, -6.0), at.call(21.0, -8.0), col.lightened(0.18), 1.2 * s)

static func shovel(v: SkelView, h: Vector2, d: Vector2, fl: float) -> void:
	var s := v.s
	var n := d.orthogonal()
	var wood := BoneArt.tint(WOODC, fl)
	var iron := BoneArt.tint(IRON, fl)
	var hi := BoneArt.tint(IRON_HI, fl)
	var butt := h - d * 17.0 * s
	var neck := h + d * 44.0 * s
	v.draw_line(butt, neck, wood, 4.0 * s)
	v.draw_line(butt - n * 6.0 * s, butt + n * 6.0 * s, wood, 3.4 * s)
	var p0 := neck - n * 11.0 * s
	var p1 := neck + n * 11.0 * s
	var p2 := neck + d * 22.0 * s + n * 9.0 * s
	var p3 := neck + d * 22.0 * s - n * 9.0 * s
	var tip := neck + d * 32.0 * s
	BoneArt.quad(v, p0, p1, p2, p3, iron)
	BoneArt.tri(v, p3, p2, tip, iron)
	v.draw_line(p3, tip, hi, 1.4 * s)
	v.draw_line(p2, tip, hi, 1.4 * s)
	v.draw_line(neck, neck + d * 20.0 * s, Color(0.2, 0.11, 0.07), 2.0 * s)
	v.draw_line(p0, p1, BoneArt.tint(Color(0.22, 0.14, 0.08), fl), 3.0 * s)
	BoneArt.hand(v, h, d, 0.6, fl)
	BoneArt.hand(v, h - d * 11.0 * s, d, 0.4, fl)

static func _lamp(v: SkelView) -> Vector2:
	return v.Lc(v.pelvis + Vector2(11.0, 8.0 + sin(v.tt * 3.0) * 1.2))

# bavero, cintura e lanterna davanti a tutto
static func front(v: SkelView, fl: float) -> void:
	var s := v.s
	var col := BoneArt.tint(CLOTH.lightened(0.07), fl)
	BoneArt.tri(v, v.Lc(v.sh_f + Vector2(4.0, -3.0)), v.Lc(v.chest + Vector2(9.0, 5.0)), v.Lc(v.chest + Vector2(1.0, 17.0)), col)
	v.draw_line(v.Lc(v.pelvis + Vector2(-10.0, -3.0)), v.Lc(v.pelvis + Vector2(12.0, -4.0)), BoneArt.tint(Color(0.3, 0.2, 0.1), fl), 2.6 * s)
	var l := _lamp(v)
	v.draw_line(v.Lc(v.pelvis + Vector2(10.0, -3.0)), l + Vector2(0.0, -5.0 * s), Color(0.5, 0.5, 0.56), 1.0 * s)
	v.draw_rect(Rect2(l.x - 4.4 * s, l.y - 5.0 * s, 8.8 * s, 10.0 * s), Color(0.16, 0.15, 0.17))
	v.draw_rect(Rect2(l.x - 3.0 * s, l.y - 3.4 * s, 6.0 * s, 6.8 * s), Color(0.75, 0.8, 0.28))

static func glow(v: SkelView, ci: CanvasItem) -> void:
	var s := v.s
	var l := _lamp(v)
	var tex := U.glow_tex()
	var k := 0.85 + 0.15 * sin(v.tt * 9.0)
	var r := 34.0 * s * k
	ci.draw_texture_rect(tex, Rect2(l.x - r, l.y - r, r * 2.0, r * 2.0), false, Color(0.7, 0.85, 0.2, 0.26))
	var rr := 7.0 * s
	ci.draw_texture_rect(tex, Rect2(l.x - rr, l.y - rr, rr * 2.0, rr * 2.0), false, Color(1.8, 2.1, 0.7, 0.9))
