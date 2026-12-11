class_name LadyView
extends Node2D
# Aspetto della Dama Pallida (e delle sue eco): velo che fluttua, abito da sposa a brandelli, mani sottili,
# maschera pallida e la corona di spine d'argento.

var e: Enemy
var alpha := 1.0
var torn := false
var echo := false
var tt := randf() * 10.0
var open := 0.0                # bocca spalancata (urlo, incantesimi)
var glow: Node2D

func _ready() -> void:
	glow = Node2D.new()
	glow.material = U.add_mat()
	glow.draw.connect(_draw_glow)
	add_child(glow)

func tick_view(dt: float) -> void:
	tt += dt
	var st := e.state
	var want := 0.0
	if st == "scream" or st == "scream_wind" or st == "roar":
		want = 1.0
	elif st == "orbs_wind" or st == "beam_wind" or st == "beam" or st == "swoop":
		want = 0.5
	open = U.damp(open, want, 10.0, dt)
	modulate.a = alpha * (0.62 if echo else 1.0)
	Redraw.req_lazy(self)
	Redraw.req_lazy(glow, self)

func _head() -> Vector2:
	return Vector2(sin(tt * 1.4) * 7.0 + float(e.face) * 5.0, -150.0)

func _draw() -> void:
	if e == null or e.dead:
		return
	var f := float(e.face)
	var sw := sin(tt * 1.4) * 6.0
	var fl := clampf(e.flash / 0.1, 0.0, 1.0)
	var head := _head()
	var waist := Vector2(sw * 0.5, -92.0)
	var chest := Vector2(sw, -120.0)
	var dress := (Color(0.36, 0.46, 0.72) if echo else Color(0.58, 0.61, 0.75)).lerp(Color.WHITE, fl)
	var shade := dress.darkened(0.38)
	# velo
	for k in (2 if torn else 1):
		var pts := PackedVector2Array()
		for i in 9:
			var u := float(i) / 8.0
			pts.append(head + Vector2(-f * u * (100.0 - 46.0 * float(k)) + sin(tt * 2.6 + u * 4.0 + float(k) * 2.0) * u * 20.0, -14.0 + u * (130.0 - 34.0 * float(k))))
		U.ribbon(self, pts, 40.0 if not torn else 24.0, 88.0 if not torn else 6.0, Color(0.8, 0.85, 1.0, 0.5), Color(0.55, 0.62, 0.95, 0.0))
	# capelli neri
	for k in 3:
		var pts := PackedVector2Array()
		for i in 6:
			var u := float(i) / 5.0
			pts.append(head + Vector2(-f * (6.0 + u * (22.0 + 14.0 * float(k))) + sin(tt * 3.1 + u * 5.0 + float(k)) * u * 9.0, -6.0 + u * (46.0 + 14.0 * float(k))))
		U.ribbon(self, pts, 13.0, 1.0, Color(0.03, 0.03, 0.06, 0.95), Color(0.05, 0.05, 0.1, 0.0))
	# gonna a brandelli
	var skirt := PackedVector2Array([waist + Vector2(-13.0, 0.0), waist + Vector2(13.0, 0.0), Vector2(42.0, -55.0)])
	var hem: Array = []
	for i in range(8, -1, -1):
		var p := Vector2(-66.0 + 16.5 * float(i), (-2.0 if i % 2 == 0 else -27.0) + sin(tt * 3.1 + float(i) * 1.7) * 5.0)
		skirt.append(p)
		hem.append(p)
	skirt.append(Vector2(-42.0, -55.0))
	draw_colored_polygon(skirt, dress)
	for i in range(0, hem.size(), 2):
		var q: Vector2 = hem[i]
		draw_line(waist + Vector2(q.x * 0.14, 4.0), q, shade, 2.4)
	draw_polyline(PackedVector2Array(hem), shade, 1.6)
	# corpetto e clavicole
	BoneArt.quad(self, chest + Vector2(-17.0, -8.0), chest + Vector2(17.0, -8.0), waist + Vector2(12.0, 3.0), waist + Vector2(-12.0, 3.0), shade)
	for i in 3:
		var y := -2.0 + float(i) * 9.0
		draw_line(chest + Vector2(-5.0, y), chest + Vector2(5.0, y + 6.0), dress, 1.2)
		draw_line(chest + Vector2(5.0, y), chest + Vector2(-5.0, y + 6.0), dress, 1.2)
	draw_line(chest + Vector2(-15.0, -9.0), chest + Vector2(0.0, -4.0), BoneArt.BONE, 2.0)
	draw_line(chest + Vector2(15.0, -9.0), chest + Vector2(0.0, -4.0), BoneArt.BONE, 2.0)
	_arms(f, chest, fl)
	# collo, ombra del velo e maschera
	draw_line(chest + Vector2(0.0, -8.0), head + Vector2(0.0, 10.0), BoneArt.BONE_SH, 4.0)
	draw_circle(head + Vector2(-f * 3.0, -2.0), 19.0, Color(0.04, 0.04, 0.09, 0.95))
	var face_c := head + Vector2(f * 3.0, 0.0)
	draw_colored_polygon(WitchArt.ellipse(face_c, 12.0, 16.0, 16), Color(0.84, 0.88, 0.93).lerp(Color.WHITE, fl))
	for s: float in [-1.0, 1.0]:
		var eye := face_c + Vector2(f * 2.0 + s * 4.6, -3.0)
		draw_colored_polygon(WitchArt.ellipse(eye, 3.0, 4.6, 10), Color(0.02, 0.02, 0.05))
		draw_line(eye + Vector2(0.0, 4.0), eye + Vector2(s * 1.4, 12.0), Color(0.12, 0.14, 0.28, 0.7), 1.4)
	draw_colored_polygon(WitchArt.ellipse(face_c + Vector2(f * 2.0, 8.0 + open * 3.0), 2.6 + open * 3.0, 1.2 + open * 8.0, 12), Color(0.02, 0.01, 0.04))
	# corona di spine d'argento
	var silver := Color(0.72, 0.76, 0.9)
	for i in 5:
		var x := -10.0 + 5.0 * float(i)
		var base := face_c + Vector2(x, -13.0 - (2.0 - absf(float(i) - 2.0)) * 1.6)
		BoneArt.tri(self, base + Vector2(-2.2, 1.0), base + Vector2(2.2, 1.0), base + Vector2(x * 0.18, -9.0 - float(i % 2 == 0) * 6.0), silver)
	draw_line(face_c + Vector2(-12.0, -11.0), face_c + Vector2(12.0, -11.0), silver, 2.0)
	draw_circle(face_c + Vector2(-f * 11.0, -9.0), 3.6, Color(0.42, 0.06, 0.14))

func _arms(f: float, chest: Vector2, fl: float) -> void:
	var st := e.state
	var raised := st == "orbs_wind" or st == "beam_wind" or st == "scream_wind" or st == "roar" or st == "rain_wind" or st == "summon_wind"
	var skin := Color(0.7, 0.76, 0.84).lerp(Color.WHITE, fl)
	for s: float in [-1.0, 1.0]:
		var sh := chest + Vector2(s * 15.0, -5.0)
		var hand := sh + Vector2(f * (28.0 + open * 20.0) + s * 7.0, 15.0 + sin(tt * 3.0 + s) * 5.0)
		if raised:
			hand = sh + Vector2(s * 40.0, -30.0 + sin(tt * 9.0 + s) * 4.0)
		elif st == "swoop":
			hand = sh + Vector2(f * 52.0 + s * 6.0, 2.0)
		var elbow := (sh + hand) * 0.5 + Vector2(s * 7.0, 13.0)
		U.ribbon(self, PackedVector2Array([sh, elbow, hand]), 8.0, 3.0, skin, skin)
		var dir := (hand - elbow).normalized()
		for k in 3:
			var d := dir.rotated((float(k) - 1.0) * 0.45)
			draw_polyline(PackedVector2Array([hand, hand + d * 9.0, hand + d.rotated(0.3 * s) * 17.0]), skin, 1.5)

func _draw_glow() -> void:
	if e == null or e.dead:
		return
	var tex := U.glow_tex()
	var f := float(e.face)
	var head := _head() + Vector2(f * 3.0, 0.0)
	var chest := Vector2(sin(tt * 1.4) * 6.0, -112.0)
	glow.draw_texture_rect(tex, Rect2(chest.x - 130.0, chest.y - 130.0, 260.0, 260.0), false, Color(0.4, 0.55, 1.0, 0.17))
	var col := Color(2.4, 0.35, 0.35) if torn and not echo else Color(0.8, 1.6, 2.4)
	for s: float in [-1.0, 1.0]:
		var eye := head + Vector2(f * 2.0 + s * 4.6, -3.0)
		var r := 5.5 * (0.85 + 0.15 * sin(tt * 12.0 + s))
		glow.draw_texture_rect(tex, Rect2(eye.x - r, eye.y - r, r * 2.0, r * 2.0), false, Color(col.r, col.g, col.b, 0.95))
	if open > 0.2:
		var m := head + Vector2(f * 2.0, 10.0)
		var r2 := 14.0 + 20.0 * open
		glow.draw_texture_rect(tex, Rect2(m.x - r2, m.y - r2, r2 * 2.0, r2 * 2.0), false, Color(0.8, 1.2, 2.4, 0.5 * open))
	var k := e.state_prog()
	match e.state:
		"orbs_wind":
			for i in 8:
				var a := tt * 3.4 + TAU * float(i) / 8.0
				var q := chest + Vector2.from_angle(a) * (96.0 - 46.0 * k)
				var r3 := 5.0 + 11.0 * k
				glow.draw_texture_rect(tex, Rect2(q.x - r3, q.y - r3, r3 * 2.0, r3 * 2.0), false, Color(0.9, 1.3, 2.6, 0.95))
		"beam_wind":
			var m2 := Vector2(0.0, -134.0)
			var r4 := 20.0 + 60.0 * k
			glow.draw_texture_rect(tex, Rect2(m2.x - r4, m2.y - r4, r4 * 2.0, r4 * 2.0), false, Color(1.3, 0.8, 2.6, 0.9))
		"scream_wind":
			for i in 3:
				var u := fposmod(k * 2.0 + float(i) / 3.0, 1.0)
				glow.draw_arc(chest, 230.0 * (1.0 - u) + 20.0, 0.0, TAU, 48, Color(1.2, 1.5, 2.6, 0.55 * u), 3.0)
		"swoop_wind":
			glow.draw_texture_rect(tex, Rect2(head.x - 46.0, head.y - 46.0, 92.0, 92.0), false, Color(2.0, 0.3, 0.4, 0.55 * k))
