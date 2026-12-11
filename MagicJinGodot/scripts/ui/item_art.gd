class_name ItemArt
extends RefCounted
# Icone delle reliquie (carte, bancarelle, interfaccia). Arcani, poteri e strade stanno in ItemArt2.

static func glow(ci: CanvasItem, c: Vector2, r: float, col: Color, a: float, t: float) -> void:
	ci.draw_texture_rect(U.glow_tex(), Rect2(c.x - r * 1.5, c.y - r * 1.5, r * 3.0, r * 3.0), false, Color(col.r, col.g, col.b, 0.3 * a * (0.85 + 0.15 * sin(t * 3.0))))

# icona generica: kind = "boon" | "relic" | "arcano" | "power" | "path" | "heart"
static func draw(ci: CanvasItem, kind: String, id: String, c: Vector2, r: float, t: float, a: float = 1.0) -> void:
	match kind:
		"boon":
			BoonArt.icon(ci, id, c, r, t, a)
		"relic":
			relic(ci, id, c, r, t, a)
		"heart":
			glow(ci, c, r, Color(1.0, 0.3, 0.4), a, t)
			HudArt.heart(ci, c, r * 0.9, Color(1.0, 0.3, 0.4, a), Color(0.5, 0.05, 0.12, a))
		_:
			ItemArt2.draw(ci, kind, id, c, r, t, a)

static func relic(ci: CanvasItem, id: String, c: Vector2, r: float, t: float, a: float) -> void:
	var col := Items.color(id)
	var cc := Color(col.r, col.g, col.b, a)
	var bone := Color(0.9, 0.88, 0.8, a)
	var ink := Color(0.05, 0.04, 0.09, a)
	var iron := Color(0.55, 0.55, 0.66, a)
	var gold := Color(1.0, 0.8, 0.36, a)
	var red := Color(0.86, 0.14, 0.24, a)
	var w := maxf(r * 0.1, 1.6)
	glow(ci, c, r, col, a, t)
	match id:
		"boia":
			ci.draw_line(c + Vector2(-0.45, 0.85) * r, c + Vector2(0.35, -0.7) * r, Color(0.45, 0.3, 0.22, a), w * 1.8)
			BoonArt._poly(ci, c, r, [Vector2(0.1, -0.45), Vector2(-0.45, -0.85), Vector2(-0.8, -0.35), Vector2(-0.35, 0.05)], iron, cc)
			BoonArt._poly(ci, c, r, [Vector2(0.35, -0.72), Vector2(0.75, -0.55), Vector2(0.6, -0.2), Vector2(0.18, -0.35)], iron, cc)
		"calamaio", "ampolla":
			var liquid := Color(0.45, 0.25, 0.95, a) if id == "calamaio" else Color(0.7, 0.4, 1.0, a)
			BoonArt._poly(ci, c, r, [Vector2(-0.22, -0.8), Vector2(0.22, -0.8), Vector2(0.22, -0.35), Vector2(0.65, 0.2), Vector2(0.5, 0.78), Vector2(-0.5, 0.78), Vector2(-0.65, 0.2), Vector2(-0.22, -0.35)], ink, cc)
			var y := 0.12 + sin(t * 3.0) * 0.05
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.52, y) * r, c + Vector2(0.52, y - 0.08) * r, c + Vector2(0.44, 0.7) * r, c + Vector2(-0.44, 0.7) * r]), liquid)
			ci.draw_rect(Rect2(c.x - 0.28 * r, c.y - 0.95 * r, 0.56 * r, 0.18 * r), gold)
			if id == "calamaio":
				ci.draw_line(c + Vector2(0.05, -0.8) * r, c + Vector2(0.85, -0.95) * r, bone, w * 1.4)
		"stivali":
			BoonArt._poly(ci, c, r, [Vector2(-0.35, -0.85), Vector2(0.2, -0.85), Vector2(0.18, 0.15), Vector2(0.8, 0.42), Vector2(0.82, 0.75), Vector2(-0.42, 0.75)], Color(0.35, 0.22, 0.18, a), cc)
			for i in 3:
				ci.draw_line(c + Vector2(-0.95, -0.2 + float(i) * 0.3) * r, c + Vector2(-0.55, -0.2 + float(i) * 0.3) * r, cc, w)
		"teschio":
			BoonArt._skull(ci, c, r * 1.35, bone, ink)
			ci.draw_circle(c + Vector2(-0.28, -0.17) * r, 0.1 * r, gold)
			ci.draw_circle(c + Vector2(0.28, -0.17) * r, 0.1 * r, gold)
		"obolo", "avidita":
			ci.draw_circle(c, 0.68 * r, gold if id == "obolo" else Color(0.6, 0.2, 0.3, a))
			ci.draw_arc(c, 0.52 * r, 0.0, TAU, 28, ink, w)
			BoonArt._skull(ci, c + Vector2(0.0, 0.02 * r), 0.62 * r, bone, ink)
			ci.draw_arc(c, 0.74 * r, t, t + 1.4, 10, cc, w)
		"lanterna":
			ci.draw_arc(c + Vector2(0.0, -0.55) * r, 0.25 * r, PI, TAU, 14, iron, w)
			BoonArt._poly(ci, c, r, [Vector2(-0.45, -0.5), Vector2(0.45, -0.5), Vector2(0.38, 0.65), Vector2(-0.38, 0.65)], ink, iron)
			FlameArt.draw(ci, c + Vector2(0.0, 0.4 * r), r * 0.75, r * 0.6, t, 0.4, 1, 0.0)
			ci.draw_rect(Rect2(c.x - 0.5 * r, c.y + 0.65 * r, r, 0.16 * r), iron)
		"spine":
			for i in 8:
				var ang := float(i) * TAU / 8.0 + t * 0.4
				var p := c + Vector2.from_angle(ang) * 0.45 * r
				ci.draw_colored_polygon(PackedVector2Array([p + Vector2.from_angle(ang + PI * 0.5) * 0.13 * r, p + Vector2.from_angle(ang) * 0.5 * r, p + Vector2.from_angle(ang - PI * 0.5) * 0.13 * r]), bone)
			ci.draw_arc(c, 0.45 * r, 0.0, TAU, 24, Color(0.35, 0.6, 0.35, a), w * 2.0)
		"cuore":
			HudArt.heart(ci, c, r * 0.9, Color(0.72, 0.2, 0.28, a), Color(0.3, 0.04, 0.08, a))
			for i in 3:
				var x := -0.35 + float(i) * 0.35
				ci.draw_line(c + Vector2(x - 0.12, -0.35) * r, c + Vector2(x + 0.12, 0.3) * r, bone, w * 0.8)
		"occhio":
			BoonArt._poly(ci, c, r, [Vector2(-0.95, 0.0), Vector2(-0.45, -0.48), Vector2(0.45, -0.48), Vector2(0.95, 0.0), Vector2(0.45, 0.48), Vector2(-0.45, 0.48)], bone, cc)
			ci.draw_circle(c, 0.36 * r, gold)
			ci.draw_rect(Rect2(c.x - 0.07 * r, c.y - 0.3 * r, 0.14 * r, 0.6 * r), ink)
		"dente":
			BoonArt._poly(ci, c, r, [Vector2(-0.5, -0.7), Vector2(0.45, -0.75), Vector2(0.3, -0.05), Vector2(0.0, 0.9), Vector2(-0.28, 0.1)], bone, cc)
			ci.draw_arc(c + Vector2(0.0, -0.75) * r, 0.2 * r, PI, TAU, 10, gold, w)
		"brace":
			FlameArt.draw(ci, c + Vector2(0.0, 0.45 * r), r * 1.35, r * 1.2, t, 0.0, 0, 0.0)
			ci.draw_circle(c + Vector2(0.0, 0.45) * r, 0.34 * r, Color(1.0, 0.45, 0.1, a))
			ci.draw_circle(c + Vector2(0.0, 0.45) * r, 0.18 * r, Color(1.8, 1.3, 0.5, a))
		"prisma":
			BoonArt._poly(ci, c, r, [Vector2(-0.12, -0.75), Vector2(0.48, 0.45), Vector2(-0.68, 0.45)], Color(0.42, 0.25, 0.8, a), bone)
			ci.draw_line(c + Vector2(-1.0, -0.1) * r, c + Vector2(-0.3, -0.05) * r, bone, w)
			for i in 3:
				ci.draw_line(c + Vector2(0.18, -0.1) * r, c + Vector2(1.0, -0.45 + float(i) * 0.42) * r, Color(0.8, 0.55 + float(i) * 0.15, 1.0, a), w * 1.2)
		"campana":
			BoonArt._poly(ci, c, r, [Vector2(-0.14, -0.75), Vector2(0.14, -0.75), Vector2(0.42, -0.3), Vector2(0.55, 0.4), Vector2(0.75, 0.6), Vector2(-0.75, 0.6), Vector2(-0.55, 0.4), Vector2(-0.42, -0.3)], Color(0.6, 0.46, 0.22, a), gold)
			ci.draw_circle(c + Vector2(sin(t * 4.0) * 0.2, 0.74) * r, 0.14 * r, gold)
		"clessidra":
			BoonArt._poly(ci, c, r, [Vector2(-0.55, -0.75), Vector2(0.55, -0.75), Vector2(0.08, 0.0), Vector2(0.55, 0.75), Vector2(-0.55, 0.75), Vector2(-0.08, 0.0)], ink, cc)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.3, 0.68) * r, c + Vector2(0.3, 0.68) * r, c + Vector2(0.0, 0.38) * r]), gold)
			ci.draw_line(c, c + Vector2(0.0, 0.4) * r, gold, w * 0.6)
			ci.draw_line(c + Vector2(0.2, -0.6) * r, c + Vector2(-0.1, -0.2) * r, bone, w * 0.6)
		"gemello":
			for side in [-1.0, 1.0]:
				var p := c + Vector2(side * 0.42, sin(t * 3.0 + side) * 0.14) * r
				ci.draw_circle(p, 0.3 * r, Color(0.55, 1.0, 0.75, a))
				ci.draw_circle(p + Vector2(-0.09, -0.04) * r, 0.06 * r, ink)
				ci.draw_circle(p + Vector2(0.09, -0.04) * r, 0.06 * r, ink)
				ci.draw_line(p + Vector2(0.0, 0.28) * r, p + Vector2(side * 0.12, 0.72) * r, Color(0.4, 0.9, 0.65, a * 0.7), w * 1.5)
		"mantello":
			BoonArt._poly(ci, c, r, [Vector2(-0.2, -0.82), Vector2(0.2, -0.82), Vector2(0.75, 0.75), Vector2(0.28, 0.5), Vector2(0.0, 0.8), Vector2(-0.28, 0.5), Vector2(-0.75, 0.75)], Color(0.45, 0.42, 0.62, a), cc)
			ci.draw_arc(c + Vector2(0.0, -0.65) * r, 0.2 * r, 0.0, TAU, 12, gold, w)
		"fenice":
			for i in 7:
				var x := -0.6 + float(i) * 0.2
				FlameArt.draw(ci, c + Vector2(x * 0.5, 0.25 - absf(x) * 0.3) * r, r * (1.0 - absf(x) * 0.5), r * 0.45, t, float(i), 0, 0.0)
			ci.draw_line(c + Vector2(-0.5, 0.85) * r, c + Vector2(0.45, -0.75) * r, gold, w * 1.2)
		"corona":
			BoonArt._poly(ci, c, r, [Vector2(-0.8, 0.45), Vector2(-0.85, -0.5), Vector2(-0.4, -0.05), Vector2(-0.12, -0.7), Vector2(0.02, -0.2), Vector2(0.18, -0.05), Vector2(0.45, -0.1), Vector2(0.85, -0.4), Vector2(0.8, 0.45)], Color(0.75, 0.55, 0.2, a), gold)
			ci.draw_line(c + Vector2(0.05, -0.15) * r, c + Vector2(-0.1, 0.42) * r, ink, w)
			ci.draw_circle(c + Vector2(-0.42, 0.22) * r, 0.1 * r, red)
		"maschera":
			BoonArt._poly(ci, c, r, [Vector2(-0.7, -0.65), Vector2(0.7, -0.65), Vector2(0.55, 0.3), Vector2(0.0, 0.85), Vector2(-0.55, 0.3)], Color(0.16, 0.08, 0.12, a), red)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.48, -0.26) * r, c + Vector2(-0.12, -0.12) * r, c + Vector2(-0.4, 0.02) * r]), Color(1.8, 0.3, 0.3, a))
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0.48, -0.26) * r, c + Vector2(0.12, -0.12) * r, c + Vector2(0.4, 0.02) * r]), Color(1.8, 0.3, 0.3, a))
		"patto":
			BoonArt._poly(ci, c, r, [Vector2(-0.6, -0.8), Vector2(0.55, -0.75), Vector2(0.62, 0.75), Vector2(-0.55, 0.8)], Color(0.82, 0.74, 0.56, a), ink)
			for i in 3:
				ci.draw_line(c + Vector2(-0.38, -0.45 + float(i) * 0.26) * r, c + Vector2(0.38, -0.43 + float(i) * 0.26) * r, ink, w * 0.8)
			ci.draw_circle(c + Vector2(0.22, 0.48) * r, 0.17 * r, red)
		_:
			ci.draw_circle(c, 0.5 * r, cc)
