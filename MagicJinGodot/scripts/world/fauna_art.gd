class_name FaunaArt
extends RefCounted
# Disegno di corvi, pipistrelli e particelle d'aria (tutti in coordinate del mondo).

const INK := Color(0.045, 0.045, 0.065)
const INK_HI := Color(0.30, 0.34, 0.52, 0.8)

static func _tf(p: Vector2, face: float, q: Vector2) -> Vector2:
	return p + Vector2(q.x * face, q.y)

static func crow(ci: CanvasItem, c: Dictionary) -> void:
	var p := Vector2(float(c["x"]), float(c["y"]))
	var f := float(c["face"])
	var tail := PackedVector2Array([_tf(p, f, Vector2(-12.0, -12.0)), _tf(p, f, Vector2(-31.0, -5.0)), _tf(p, f, Vector2(-28.0, 0.0)), _tf(p, f, Vector2(-10.0, -5.0))])
	var body := PackedVector2Array()
	for i in 14:
		var a := TAU * float(i) / 14.0
		body.append(_tf(p, f, Vector2(cos(a) * 15.0, -10.0 + sin(a) * 8.5)))
	if c["st"] == "sit":
		ci.draw_line(_tf(p, f, Vector2(-2.0, -3.0)), _tf(p, f, Vector2(-2.0, 1.0)), Color(0.2, 0.2, 0.25), 1.6)
		ci.draw_line(_tf(p, f, Vector2(4.0, -3.0)), _tf(p, f, Vector2(4.0, 1.0)), Color(0.2, 0.2, 0.25), 1.6)
		var bob := sin(float(c["t"]) * 1.4 + float(c["ph"])) * 0.8
		ci.draw_colored_polygon(tail, INK)
		ci.draw_colored_polygon(body, INK)
		ci.draw_circle(_tf(p, f, Vector2(13.0, -17.0 + bob)), 6.2, INK)
		ci.draw_colored_polygon(PackedVector2Array([_tf(p, f, Vector2(17.0, -18.5 + bob)), _tf(p, f, Vector2(27.0, -14.5 + bob)), _tf(p, f, Vector2(17.0, -13.0 + bob))]), Color(0.16, 0.15, 0.18))
		ci.draw_circle(_tf(p, f, Vector2(14.6, -18.4 + bob)), 1.2, Color(0.92, 0.9, 0.8))
		ci.draw_polyline(PackedVector2Array([_tf(p, f, Vector2(-8.0, -17.5)), _tf(p, f, Vector2(2.0, -19.0)), _tf(p, f, Vector2(10.0, -14.0))]), INK_HI, 1.3)
		return
	# in volo: ali che battono
	var s := sin(float(c["ph"]))
	var wy := -12.0 - 30.0 * s
	var wx := 4.0 - 8.0 * absf(cos(float(c["ph"])))
	for side in [-1.0, 1.0]:
		var o: float = float(side) * 3.0
		BoneArt.quad(ci, _tf(p, f, Vector2(-9.0 + o, -12.0)), _tf(p, f, Vector2(9.0 + o, -12.0)), _tf(p, f, Vector2(wx + 16.0 + o * 2.0, wy)), _tf(p, f, Vector2(wx - 10.0 + o * 2.0, wy + 6.0)), INK if side < 0.0 else Color(0.075, 0.075, 0.1))
	ci.draw_colored_polygon(tail, INK)
	ci.draw_colored_polygon(body, INK)
	ci.draw_circle(_tf(p, f, Vector2(13.0, -15.0)), 6.2, INK)
	ci.draw_colored_polygon(PackedVector2Array([_tf(p, f, Vector2(17.0, -16.5)), _tf(p, f, Vector2(27.0, -12.5)), _tf(p, f, Vector2(17.0, -11.0))]), Color(0.16, 0.15, 0.18))

static func bat(ci: CanvasItem, b: Dictionary) -> void:
	var p := Vector2(float(b["x"]), float(b["y"]))
	if b["st"] == "hang":
		# appeso a testa in giu': ali richiuse a goccia
		var sway := sin(float(b["t"]) * 0.8 + float(b["ph"])) * 1.2
		var body := PackedVector2Array([p + Vector2(-5.0 + sway, 0.0), p + Vector2(5.0 + sway, 0.0), p + Vector2(7.0 + sway, 12.0), p + Vector2(0.0 + sway, 24.0), p + Vector2(-7.0 + sway, 12.0)])
		ci.draw_colored_polygon(body, INK)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-5.0 + sway, 24.0), p + Vector2(0.0 + sway, 28.0), p + Vector2(5.0 + sway, 24.0), p + Vector2(0.0 + sway, 19.0)]), Color(0.06, 0.06, 0.08))
		ci.draw_line(p + Vector2(-3.0, 0.0), p + Vector2(-3.0, -5.0), Color(0.12, 0.12, 0.15), 1.4)
		ci.draw_line(p + Vector2(3.0, 0.0), p + Vector2(3.0, -5.0), Color(0.12, 0.12, 0.15), 1.4)
		return
	var ph := float(b["ph"])
	var s := sin(ph)
	var spread := 20.0 + 6.0 * s
	var lift := -16.0 * s
	var face := 1.0 if float(b["vx"]) >= 0.0 else -1.0
	for side in [-1.0, 1.0]:
		var wing := PackedVector2Array([p + Vector2(side * 3.0, -2.0), p + Vector2(side * spread, lift - 4.0), p + Vector2(side * (spread * 0.62), lift * 0.5 + 6.0), p + Vector2(side * (spread * 0.38), lift * 0.2 + 2.0), p + Vector2(side * 4.0, 7.0)])
		BoneArt.tri(ci, wing[0], wing[1], wing[2], INK)
		BoneArt.tri(ci, wing[0], wing[2], wing[3], INK)
		BoneArt.tri(ci, wing[0], wing[3], wing[4], INK)
		ci.draw_polyline(PackedVector2Array([wing[1], wing[2], wing[3]]), Color(0.1, 0.09, 0.13), 1.2)
	ci.draw_circle(p + Vector2(0.0, 1.0), 5.2, INK)
	ci.draw_circle(p + Vector2(face * 1.0, -4.0), 3.6, INK)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-3.5, -6.0), p + Vector2(-2.0, -11.5), p + Vector2(-0.5, -6.0)]), INK)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0.5, -6.0), p + Vector2(2.0, -11.5), p + Vector2(3.5, -6.0)]), INK)
	ci.draw_circle(p + Vector2(face * 2.2, -4.6), 0.9, Color(1.0, 0.25, 0.2))

static func flake(ci: CanvasItem, f: Dictionary, t: float) -> void:
	var p: Vector2 = f["p"]
	var col: Color = f["col"]
	var sz: float = f["sz"]
	var tw := 0.75 + 0.25 * sin(t * 3.0 + float(f["ph"]) * 2.0)
	if int(f["kind"]) == 1:
		# brace che sale: nucleo caldo e alone
		var tex := U.glow_tex()
		var r := sz * (0.8 + 0.2 * sin(t * 9.0 + float(f["ph"])))
		ci.draw_texture_rect(tex, Rect2(p.x - r * 2.0, p.y - r * 2.0, r * 4.0, r * 4.0), false, Color(col.r, col.g, col.b, col.a * 0.45 * tw))
		ci.draw_texture_rect(tex, Rect2(p.x - r * 0.5, p.y - r * 0.5, r, r), false, Color(col.r * 1.8, col.g * 1.8, col.b * 1.8, col.a * tw))
	else:
		ci.draw_rect(Rect2(p.x - sz * 0.5, p.y - sz * 0.5, sz, sz), Color(col.r, col.g, col.b, col.a * tw))
