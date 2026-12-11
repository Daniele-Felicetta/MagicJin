class_name BomberArt
extends RefCounted
# Il barilotto dell'artificiere, tenuto stretto fra le braccia: doghe, cerchi di ferro e miccia.

static func _center(v: SkelView) -> Vector2:
	return v.Lc(v.chest + Vector2(18.0, 8.0))

static func keg(v: SkelView, fl: float) -> void:
	var s := v.s
	var c := _center(v)
	var lit := v.e.state == "windup"
	var wood := BoneArt.tint(Color(0.34, 0.2, 0.1), fl)
	if lit:
		var k := 0.5 + 0.5 * sin(v.tt * (18.0 + 30.0 * v.prog()))
		wood = wood.lerp(Color(1.0, 0.45, 0.2), 0.75 * k)
	v.draw_colored_polygon(WitchArt.ellipse(c, 11.0 * s, 14.0 * s, 14), wood)
	for x: float in [-5.0, 0.0, 5.0]:
		v.draw_line(c + Vector2(x * s, -12.0 * s), c + Vector2(x * s, 12.0 * s), Color(0.13, 0.08, 0.05), 1.0 * s)
	for y: float in [-8.0, 7.0]:
		v.draw_line(c + Vector2(-10.0 * s, y * s), c + Vector2(10.0 * s, y * s), Color(0.34, 0.34, 0.42), 2.4 * s)
	v.draw_polyline(PackedVector2Array([c + Vector2(0.0, -14.0 * s), c + Vector2(3.0 * v.fv * s, -19.0 * s), c + Vector2(1.0 * v.fv * s, -23.0 * s)]), Color(0.6, 0.5, 0.34), 1.8 * s)
	BoneArt.hand(v, v.Lc(v.hand_f), Vector2(v.fv, 0.0), 0.5, fl)
	BoneArt.hand(v, v.Lc(v.hand_b), Vector2(v.fv, 0.2), 0.4, fl)

static func glow(v: SkelView, ci: CanvasItem) -> void:
	var s := v.s
	var tip := _center(v) + Vector2(1.0 * v.fv * s, -23.0 * s)
	var tex := U.glow_tex()
	var lit := v.e.state == "windup"
	var r := (13.0 if lit else 6.0) * s * (0.8 + 0.2 * sin(v.tt * 23.0))
	ci.draw_texture_rect(tex, Rect2(tip.x - r, tip.y - r, r * 2.0, r * 2.0), false, Color(2.2, 1.2, 0.4, 0.95))
	if lit:
		var c := _center(v)
		var rr := 40.0 + 46.0 * v.prog()
		ci.draw_texture_rect(tex, Rect2(c.x - rr, c.y - rr, rr * 2.0, rr * 2.0), false, Color(1.0, 0.35, 0.12, 0.3 + 0.3 * v.prog()))
