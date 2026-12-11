class_name WyrmArt
extends Node2D
# Disegno della Serpe d'Ossa: cranio allungato con corna e mandibola, vertebre con costole a uncino, coda appuntita.

const HORN := Color(0.46, 0.34, 0.24)
const SKULL := [Vector2(-42, -22), Vector2(-14, -35), Vector2(16, -31), Vector2(46, -16), Vector2(66, -4), Vector2(58, 5), Vector2(14, 7), Vector2(-24, 12), Vector2(-46, -4)]
const JAW := [Vector2(-22, 11), Vector2(14, 12), Vector2(54, 11), Vector2(62, 17), Vector2(34, 28), Vector2(-6, 27)]

var e: Wyrm
var jaw := 0.2
var tt := 0.0
var glow: Node2D

func _ready() -> void:
	glow = Node2D.new()
	glow.material = U.add_mat()
	glow.draw.connect(_draw_glow)
	add_child(glow)

func tick_view(dt: float) -> void:
	tt += dt
	var st := e.state
	var want := 0.14 + 0.1 * sin(tt * 3.0)
	if st == "spit_wind" or st == "rain_wind" or st == "roar" or st == "charge" or st == "leap":
		want = 0.95
	elif st == "stunned":
		want = 0.55
	jaw = U.damp(jaw, want, 10.0, dt)
	visible = e.b.center().y < e.floor_y() + 30.0
	Redraw.req(self)
	Redraw.req(glow)

# la testa guarda dove va; andando a sinistra si specchia per non capovolgersi
func _xf() -> Transform2D:
	var flip := 1.0 if cos(e.heading) >= -0.05 else -1.0
	var x := Vector2.from_angle(e.heading)
	var y := x.orthogonal() * -flip
	return Transform2D(x, y, Vector2(0.0, -e.b.h * 0.5))

func _draw() -> void:
	if e == null or e.dead:
		return
	var fl := clampf(e.flash / 0.1, 0.0, 1.0)
	var bone := BoneArt.tint(BoneArt.BONE, fl)
	var sh := BoneArt.tint(BoneArt.BONE_SH, fl)
	var xf := _xf()
	draw_set_transform_matrix(xf)
	# corna e spine della nuca
	for k in 2:
		var o := Vector2(-18.0 - float(k) * 12.0, -28.0 + float(k) * 8.0)
		draw_polyline(PackedVector2Array([o, o + Vector2(-22.0, -20.0 + float(k) * 6.0), o + Vector2(-56.0, -22.0 + float(k) * 10.0)]), HORN, 9.0 - float(k) * 3.0)
		draw_polyline(PackedVector2Array([o, o + Vector2(-22.0, -20.0 + float(k) * 6.0), o + Vector2(-56.0, -22.0 + float(k) * 10.0)]), BoneArt.BONE_SH, 3.0)
	# mandibola (ruota sulla cerniera)
	var hinge := Vector2(-24.0, 8.0)
	var rot := Transform2D(jaw * 0.55, Vector2.ZERO)
	var jp := PackedVector2Array()
	for v: Vector2 in JAW:
		jp.append(hinge + rot.basis_xform(v - hinge))
	draw_colored_polygon(jp, sh)
	for i in 6:
		var at := hinge + rot.basis_xform(Vector2(6.0 + float(i) * 9.0, 12.0) - hinge)
		BoneArt.tri(self, at + Vector2(-3.0, 0.0), at + Vector2(3.0, 0.0), at + rot.basis_xform(Vector2(1.0, -9.0)), BoneArt.BONE_HI)
	# cranio
	draw_colored_polygon(PackedVector2Array(SKULL), bone)
	for i in 6:
		var at := Vector2(8.0 + float(i) * 9.5, 6.5 - float(i) * 0.4)
		BoneArt.tri(self, at + Vector2(-3.0, 0.0), at + Vector2(3.0, 0.0), at + Vector2(0.0, 10.0 + float(i % 2) * 3.0), BoneArt.BONE_HI)
	draw_circle(Vector2(6.0, -15.0), 10.5, BoneArt.DARK)
	draw_circle(Vector2(46.0, -8.0), 3.4, BoneArt.DARK)
	draw_polyline(PackedVector2Array([Vector2(-14, -35), Vector2(-4, -18), Vector2(-20, -6)]), sh, 2.0)
	draw_polyline(PackedVector2Array([Vector2(18, -28), Vector2(30, -14), Vector2(24, -2)]), sh, 1.6)
	draw_polyline(PackedVector2Array([Vector2(-6, -30), Vector2(18, -29), Vector2(44, -15)]), BoneArt.BONE_HI, 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_glow() -> void:
	if e == null or e.dead:
		return
	var tex := U.glow_tex()
	var xf := _xf()
	var eye := xf * Vector2(6.0, -15.0)
	var angry := e.state == "charge_wind" or e.state == "charge"
	var col := Color(2.6, 0.35, 0.2) if angry else Color(2.2, 1.4, 0.4)
	if e.state == "stunned":
		col = Color(0.8, 0.8, 1.4)
	var r := 11.0 * (0.85 + 0.15 * sin(tt * 13.0))
	glow.draw_texture_rect(tex, Rect2(eye.x - r, eye.y - r, r * 2.0, r * 2.0), false, Color(col.r, col.g, col.b, 0.95))
	glow.draw_texture_rect(tex, Rect2(eye.x - r * 3.4, eye.y - r * 3.4, r * 6.8, r * 6.8), false, Color(col.r, col.g, col.b, 0.2))
	if e.state == "spit_wind" or e.state == "rain_wind":
		var m := xf * Vector2(36.0, 12.0)
		var k := e.state_prog()
		var r2 := 14.0 + 40.0 * k
		glow.draw_texture_rect(tex, Rect2(m.x - r2, m.y - r2, r2 * 2.0, r2 * 2.0), false, Color(1.8, 1.2, 0.5, 0.4 + 0.5 * k))
	if e.state == "charge_wind":                       # la linea della carica
		var c := Vector2(0.0, -e.b.h * 0.5)
		var k2 := e.state_prog()
		glow.draw_line(c + e.aim * 70.0, c + e.aim * 900.0, Color(1.6, 0.25, 0.2, 0.2 + 0.55 * k2), 2.0 + 5.0 * k2)

static func segment(ci: CanvasItem, s: WyrmSeg) -> void:
	var r := s.b.w * 0.5
	var fl := clampf(s.flash / 0.1, 0.0, 1.0)
	var bone := BoneArt.tint(BoneArt.BONE, fl)
	var sh := BoneArt.tint(BoneArt.BONE_SH, fl)
	var last: bool = s.head != null and not s.head.segs.is_empty() and s.head.segs[-1] == s
	ci.draw_set_transform(Vector2(0.0, -r), s.heading, Vector2.ONE)
	if last:
		BoneArt.tri(ci, Vector2(0.0, -r * 0.45), Vector2(0.0, r * 0.45), Vector2(-r * 2.4, 0.0), bone)
	for side: float in [-1.0, 1.0]:
		var rib := PackedVector2Array([Vector2(2.0, side * r * 0.4), Vector2(-r * 0.15, side * r * 1.12), Vector2(-r * 0.86, side * r * 1.34)])
		ci.draw_polyline(rib, sh, r * 0.24)
		ci.draw_polyline(rib, bone, r * 0.11)
	ci.draw_circle(Vector2.ZERO, r * 0.66, sh)
	ci.draw_circle(Vector2(1.0, -r * 0.07), r * 0.52, bone)
	ci.draw_circle(Vector2.ZERO, r * 0.2, BoneArt.DARK)
	ci.draw_line(Vector2(r * 0.55, 0.0), Vector2(r * 0.95, 0.0), bone, r * 0.3)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
