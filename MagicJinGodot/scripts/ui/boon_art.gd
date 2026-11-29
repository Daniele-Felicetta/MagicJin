class_name BoonArt
extends RefCounted
# Le icone dei doni degli altari, disegnate con poche primitive: servono nelle carte di scelta e nella riga dell'interfaccia.

static func _skull(ci: CanvasItem, p: Vector2, s: float, bone: Color, hole: Color) -> void:
	ci.draw_circle(p + Vector2(0.0, -0.1 * s), 0.5 * s, bone)
	ci.draw_rect(Rect2(p.x - 0.25 * s, p.y + 0.2 * s, 0.5 * s, 0.3 * s), bone)
	ci.draw_circle(p + Vector2(-0.2 * s, -0.12 * s), 0.14 * s, hole)
	ci.draw_circle(p + Vector2(0.2 * s, -0.12 * s), 0.14 * s, hole)

static func _poly(ci: CanvasItem, c: Vector2, r: float, pts: Array, fill: Color, line: Color) -> void:
	var v := PackedVector2Array()
	for q in pts:
		v.append(c + (q as Vector2) * r)
	ci.draw_colored_polygon(v, fill)
	v.append(v[0])
	ci.draw_polyline(v, line, maxf(r * 0.07, 1.5))

# id del dono, centro, raggio (circa meta' del lato), tempo (per le animazioni), trasparenza
static func icon(ci: CanvasItem, id: String, c: Vector2, r: float, t: float, a: float = 1.0) -> void:
	var col: Color = Boons.COLOR[id]
	var cc := Color(col.r, col.g, col.b, a)
	var bone := Color(0.9, 0.88, 0.8, a)
	var ink := Color(0.05, 0.04, 0.09, a)
	var w := maxf(r * 0.1, 1.6)
	ci.draw_texture_rect(U.glow_tex(), Rect2(c.x - r * 1.5, c.y - r * 1.5, r * 3.0, r * 3.0), false, Color(col.r, col.g, col.b, 0.32 * a * (0.85 + 0.15 * sin(t * 3.0))))
	match id:
		"raven":
			_poly(ci, c, r, [Vector2(-0.15, 0.0), Vector2(-1.0, -0.6), Vector2(-0.8, 0.05), Vector2(-0.35, 0.3)], ink, cc)
			_poly(ci, c, r, [Vector2(0.15, 0.0), Vector2(0.95, -0.7), Vector2(0.75, 0.05), Vector2(0.3, 0.3)], ink, cc)
			ci.draw_circle(c + Vector2(0.0, 0.18) * r, 0.36 * r, ink)
			ci.draw_arc(c + Vector2(0.0, 0.18) * r, 0.36 * r, 0.0, TAU, 20, cc, w)
			ci.draw_circle(c + Vector2(0.1, -0.28) * r, 0.2 * r, ink)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0.28, -0.32) * r, c + Vector2(0.6, -0.22) * r, c + Vector2(0.28, -0.14) * r]), cc)
			ci.draw_circle(c + Vector2(0.14, -0.31) * r, 0.05 * r, bone)
		"echo":
			for i in 3:
				var o := float(i) * 0.3
				ci.draw_polyline(PackedVector2Array([c + Vector2(-0.95 + o, -0.5) * r, c + Vector2(-0.5 + o, 0.0) * r, c + Vector2(-0.95 + o, 0.5) * r]), Color(col.r, col.g, col.b, a * (0.3 + 0.3 * float(i))), w * 1.4)
			ci.draw_arc(c + Vector2(0.55, 0.0) * r, 0.34 * r, 0.0, TAU, 24, cc, w)
			ci.draw_circle(c + Vector2(0.55, 0.0) * r, 0.14 * r, bone)
		"blackfire":
			FlameArt.draw(ci, c + Vector2(0.0, 0.6 * r), r * 1.3, r * 1.5, t, 0.0, 2, 0.0)
			ci.draw_arc(c + Vector2(0.0, 0.62 * r), 0.55 * r, 0.1, PI - 0.1, 16, cc, w)
		"thirst":
			_poly(ci, c, r, [Vector2(-0.65, -0.5), Vector2(0.65, -0.5), Vector2(0.48, 0.08), Vector2(0.0, 0.34), Vector2(-0.48, 0.08)], ink, cc)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.55, -0.35) * r, c + Vector2(0.55, -0.35) * r, c + Vector2(0.4, 0.05) * r, c + Vector2(0.0, 0.26) * r, c + Vector2(-0.4, 0.05) * r]), Color(0.3, 1.0, 0.65, a * 0.8))
			ci.draw_line(c + Vector2(0.0, 0.34) * r, c + Vector2(0.0, 0.72) * r, cc, w * 1.4)
			ci.draw_line(c + Vector2(-0.38, 0.78) * r, c + Vector2(0.38, 0.78) * r, cc, w * 1.4)
			for i in 3:
				ci.draw_circle(c + Vector2((float(i) - 1.0) * 0.32, -0.7 - fposmod(t * 0.6 + float(i) * 0.33, 1.0) * 0.4) * r, 0.07 * r, Color(0.7, 1.0, 0.85, a))
		"heart":
			HudArt.heart(ci, c, r * 0.95, Color(1.0, 0.3, 0.4, a), Color(0.5, 0.05, 0.12, a))
		"voice":
			for i in 3:
				ci.draw_arc(c + Vector2(-0.5, 0.0) * r, r * (0.4 + 0.3 * float(i)), -0.95, 0.95, 14, Color(col.r, col.g, col.b, a * (1.0 - 0.28 * float(i))), w * 1.3)
			ci.draw_circle(c + Vector2(-0.55, 0.0) * r, 0.2 * r, bone)
		"legion":
			_skull(ci, c + Vector2(0.0, -0.4) * r, 0.7 * r, bone, ink)
			_skull(ci, c + Vector2(-0.55, 0.3) * r, 0.62 * r, Color(0.7, 0.95, 0.9, a), ink)
			_skull(ci, c + Vector2(0.55, 0.3) * r, 0.62 * r, Color(0.7, 0.95, 0.9, a), ink)
		"gale":
			for k in 3:
				var y0 := (float(k) - 1.0) * 0.46
				var pts := PackedVector2Array()
				for i in 12:
					var x := -0.9 + 1.6 * float(i) / 11.0
					pts.append(c + Vector2(x, y0 + sin(x * 4.5 + t * 3.0 + float(k)) * 0.1) * r)
				ci.draw_polyline(pts, Color(col.r, col.g, col.b, a * (1.0 - 0.2 * float(k))), w * 1.3)
				ci.draw_arc(pts[11] + Vector2(0.0, -0.1 * r), 0.1 * r, -PI * 0.5, PI, 8, cc, w)
		"shroud":
			_poly(ci, c, r, [Vector2(0.0, -0.95), Vector2(0.55, -0.45), Vector2(0.85, 0.9), Vector2(-0.85, 0.9), Vector2(-0.55, -0.45)], ink, cc)
			ci.draw_circle(c + Vector2(0.0, -0.3) * r, 0.26 * r, Color(0, 0, 0, a))
			ci.draw_circle(c + Vector2(-0.09, -0.32) * r, 0.05 * r, Color(1.6, 1.2, 2.4, a))
			ci.draw_circle(c + Vector2(0.09, -0.32) * r, 0.05 * r, Color(1.6, 1.2, 2.4, a))
		"pyre":
			FlameArt.draw(ci, c + Vector2(0.0, 0.35 * r), r * 1.2, r * 1.4, t, 0.0, 0, 0.0)
			ci.draw_line(c + Vector2(-0.7, 0.75) * r, c + Vector2(0.7, 0.35) * r, bone, w * 1.5)
			ci.draw_line(c + Vector2(-0.7, 0.35) * r, c + Vector2(0.7, 0.75) * r, bone, w * 1.5)
		"wisps":
			_skull(ci, c, 0.55 * r, Color(0.7, 0.95, 0.85, a * 0.8), ink)
			for i in 5:
				ci.draw_circle(c + Vector2.from_angle(t * 1.2 + float(i) * TAU / 5.0) * 0.8 * r, 0.14 * r, Color(0.7, 1.0, 0.85, a))
		"kamikaze":
			var star := PackedVector2Array()
			for i in 16:
				star.append(c + Vector2.from_angle(float(i) * TAU / 16.0 + t * 0.3) * r * (1.0 if i % 2 == 0 else 0.6))
			ci.draw_colored_polygon(star, Color(col.r, col.g, col.b, a * 0.55))
			_skull(ci, c, 0.8 * r, bone, ink)
