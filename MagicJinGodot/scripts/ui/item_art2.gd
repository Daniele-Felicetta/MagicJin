class_name ItemArt2
extends RefCounted
# Icone di arcani, poteri di movimento e strade tra un livello e l'altro.

static func draw(ci: CanvasItem, kind: String, id: String, c: Vector2, r: float, t: float, a: float) -> void:
	var bone := Color(0.9, 0.88, 0.8, a)
	var ink := Color(0.05, 0.04, 0.09, a)
	var w := maxf(r * 0.1, 1.6)
	var col := Color(0.8, 0.7, 1.0)
	if kind == "arcano":
		col = Arcana.COLOR[id]
	elif kind == "power":
		col = Powers.COLOR[id]
	var cc := Color(col.r, col.g, col.b, a)
	ItemArt.glow(ci, c, r, col, a, t)
	match id:
		"fulmine":
			BoonArt._poly(ci, c, r, [Vector2(0.15, -0.95), Vector2(-0.5, 0.08), Vector2(-0.08, 0.08), Vector2(-0.28, 0.95), Vector2(0.52, -0.2), Vector2(0.08, -0.2), Vector2(0.45, -0.95)], Color(0.75, 0.9, 1.0, a), cc)
		"gelo":
			for i in 6:
				var d := Vector2.from_angle(float(i) * TAU / 6.0 + t * 0.3)
				ci.draw_line(c, c + d * 0.9 * r, cc, w * 1.2)
				for k in [0.45, 0.68]:
					var p: Vector2 = c + d * float(k) * r
					ci.draw_line(p, p + d.rotated(0.8) * 0.24 * r, bone, w * 0.8)
					ci.draw_line(p, p + d.rotated(-0.8) * 0.24 * r, bone, w * 0.8)
		"vortice":
			for i in 4:
				var rr := (0.22 + float(i) * 0.22) * r
				var a0 := -t * (4.0 - float(i) * 0.6) + float(i) * 1.7
				ci.draw_arc(c, rr, a0, a0 + 4.0, 24, Color(col.r, col.g, col.b, a * (1.0 - float(i) * 0.18)), w * 1.3)
			ci.draw_circle(c, 0.14 * r, ink)
		"scudo":
			BoonArt._skull(ci, c, 0.6 * r, bone, ink)
			for i in 6:
				var ang := t * 2.0 + float(i) * TAU / 6.0
				var p := c + Vector2.from_angle(ang) * 0.8 * r
				var d := Vector2.from_angle(ang * 2.0) * 0.17 * r
				ci.draw_line(p - d, p + d, cc, w * 1.5)
		"meteore":
			for s in [[-0.35, -0.2, 0.3], [0.35, 0.35, 0.34], [0.45, -0.5, 0.2]]:
				var p := c + Vector2(s[0], s[1]) * r
				ci.draw_line(p, p + Vector2(-0.45, -0.55) * r, Color(1.0, 0.45, 0.1, a * 0.7), w * 2.2)
				ci.draw_circle(p, float(s[2]) * r, Color(1.0, 0.5, 0.12, a))
				ci.draw_circle(p, float(s[2]) * 0.55 * r, Color(1.8, 1.4, 0.6, a))
		"spettro":
			var bob := sin(t * 3.0) * 0.06
			BoonArt._poly(ci, c + Vector2(0.0, bob * r), r, [Vector2(0.0, -0.9), Vector2(0.52, -0.6), Vector2(0.6, 0.1), Vector2(0.72, 0.8), Vector2(0.32, 0.5), Vector2(0.0, 0.82), Vector2(-0.32, 0.5), Vector2(-0.72, 0.8), Vector2(-0.6, 0.1), Vector2(-0.52, -0.6)], Color(0.4, 0.85, 0.65, a * 0.75), cc)
			ci.draw_circle(c + Vector2(-0.2, -0.38 + bob) * r, 0.1 * r, ink)
			ci.draw_circle(c + Vector2(0.2, -0.38 + bob) * r, 0.1 * r, ink)
		"triplo":
			for i in 3:
				var y := 0.55 - float(i) * 0.52 + sin(t * 4.0 - float(i)) * 0.05
				ci.draw_polyline(PackedVector2Array([c + Vector2(-0.55, y + 0.25) * r, c + Vector2(0.0, y - 0.12) * r, c + Vector2(0.55, y + 0.25) * r]), Color(col.r, col.g, col.b, a * (0.55 + 0.22 * float(i))), w * 1.8)
		"planata":
			var f := sin(t * 3.0) * 0.1
			for side in [-1.0, 1.0]:
				BoonArt._poly(ci, c, r, [Vector2(side * 0.08, 0.05), Vector2(side * 0.95, -0.65 + f), Vector2(side * 0.8, -0.1 + f), Vector2(side * 0.62, 0.0), Vector2(side * 0.55, 0.35), Vector2(side * 0.3, 0.2), Vector2(side * 0.15, 0.45)], ink, cc)
			ci.draw_circle(c + Vector2(0.0, 0.05) * r, 0.18 * r, bone)
		"schianto":
			BoonArt._poly(ci, c, r, [Vector2(-0.22, -0.95), Vector2(0.22, -0.95), Vector2(0.22, -0.15), Vector2(0.55, -0.15), Vector2(0.0, 0.5), Vector2(-0.55, -0.15), Vector2(-0.22, -0.15)], Color(col.r * 0.7, col.g * 0.7, col.b, a), bone)
			ci.draw_line(c + Vector2(-0.95, 0.72) * r, c + Vector2(0.95, 0.72) * r, bone, w * 1.4)
			for side in [-1.0, 1.0]:
				ci.draw_line(c + Vector2(side * 0.3, 0.68) * r, c + Vector2(side * 0.75, 0.35) * r, cc, w)
		"scia":
			for i in 4:
				var x := -0.7 + float(i) * 0.46
				FlameArt.draw(ci, c + Vector2(x, 0.55) * r, r * (0.45 + float(i) * 0.24), r * 0.5, t, float(i) * 1.3, 0, 0.0)
			ci.draw_line(c + Vector2(-0.9, 0.7) * r, c + Vector2(0.9, 0.7) * r, bone, w)
		# ---------- strade ----------
		"scala":
			for i in 4:
				ci.draw_rect(Rect2(c.x + (-0.8 + float(i) * 0.4) * r, c.y + (-0.55 + float(i) * 0.32) * r, 0.42 * r, (1.35 - float(i) * 0.32) * r), Color(0.45, 0.43, 0.55, a))
				ci.draw_line(c + Vector2(-0.8 + float(i) * 0.4, -0.55 + float(i) * 0.32) * r, c + Vector2(-0.38 + float(i) * 0.4, -0.55 + float(i) * 0.32) * r, bone, w)
		"orda":
			for s in [[-0.5, -0.35, 0.65], [0.45, -0.4, 0.6], [0.0, 0.05, 0.9], [-0.55, 0.5, 0.55], [0.55, 0.48, 0.55]]:
				BoonArt._skull(ci, c + Vector2(s[0], s[1]) * r, float(s[2]) * r, Color(0.95, 0.78, 0.72, a), ink)
		"notte":
			ci.draw_circle(c, 0.62 * r, Color(0.75, 0.8, 1.0, a))
			ci.draw_circle(c + Vector2(0.28, -0.18) * r, 0.55 * r, Color(0.03, 0.02, 0.08, a))
			for i in 4:
				ci.draw_circle(c + Vector2(cos(float(i) * 2.1) * 0.85, sin(float(i) * 3.3) * 0.7) * r, 0.05 * r * (1.0 + sin(t * 3.0 + float(i))), bone)
		"campioni":
			BoonArt._skull(ci, c + Vector2(0.0, 0.2) * r, 1.2 * r, bone, ink)
			BoonArt._poly(ci, c, r, [Vector2(-0.5, -0.45), Vector2(-0.55, -0.95), Vector2(-0.22, -0.68), Vector2(0.0, -0.98), Vector2(0.22, -0.68), Vector2(0.55, -0.95), Vector2(0.5, -0.45)], Color(1.0, 0.75, 0.25, a), ink)
		_:
			ci.draw_circle(c, 0.5 * r, cc)
