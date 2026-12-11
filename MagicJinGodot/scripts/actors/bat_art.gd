class_name BatArt
extends Node2D
# Aspetto del pipistrello: corpo scuro, ali di membrana che battono, orecchie a punta e occhi rossi.

var e: BatFoe
var flap := randf() * 10.0
var glow: Node2D

func _ready() -> void:
	glow = Node2D.new()
	glow.material = U.add_mat()
	glow.draw.connect(_draw_glow)
	add_child(glow)

func tick_view(dt: float) -> void:
	flap += dt * (30.0 if e.state == "windup" else 15.0)
	Redraw.req(self)
	Redraw.req(glow)

func _draw() -> void:
	if e == null or e.dead:
		return
	var c := Vector2(0.0, -17.0)
	var f := float(e.face)
	var fl := clampf(e.flash / 0.1, 0.0, 1.0)
	var wing := Color(0.17, 0.08, 0.21).lerp(Color.WHITE, fl)
	var rim := Color(0.5, 0.24, 0.55).lerp(Color.WHITE, fl)
	var body := Color(0.12, 0.06, 0.15).lerp(Color.WHITE, fl)
	var a := -0.75 if e.state == "dive" else sin(flap) * 0.95
	for s: float in [-1.0, 1.0]:
		var sh := c + Vector2(s * 6.0, -3.0)
		var elbow := sh + Vector2(s * 19.0, -15.0 * a - 6.0)
		var tip := sh + Vector2(s * 39.0, -25.0 * a + 5.0)
		var f1 := sh + Vector2(s * 28.0, 10.0 - 9.0 * a)
		var f2 := sh + Vector2(s * 14.0, 13.0 - 4.0 * a)
		BoneArt.tri(self, sh, elbow, f2, wing)
		BoneArt.tri(self, elbow, tip, f1, wing)
		BoneArt.tri(self, elbow, f1, f2, wing)
		draw_line(sh, elbow, rim, 2.6)
		draw_line(elbow, tip, rim, 2.0)
		draw_line(elbow, f1, rim, 1.2)
		draw_line(elbow, f2, rim, 1.0)
	draw_colored_polygon(WitchArt.ellipse(c, 8.0, 12.0, 12), body)
	var head := c + Vector2(f * 3.0, -10.0)
	for s: float in [-1.0, 1.0]:
		BoneArt.tri(self, head + Vector2(s * 6.0, -2.0), head + Vector2(s * 8.0, -15.0), head + Vector2(s * 1.0, -6.0), rim)
	draw_circle(head, 7.5, body)
	var fang := Color(0.9, 0.86, 0.74)
	draw_line(head + Vector2(f * 2.0, 3.0), head + Vector2(f * 2.0, 8.0), fang, 1.4)
	draw_line(head + Vector2(f * 6.0, 3.0), head + Vector2(f * 6.0, 7.0), fang, 1.4)
	draw_line(c + Vector2(-4.0, 2.0), c + Vector2(4.0, 2.0), rim, 1.0)
	draw_line(c + Vector2(-3.0, 6.0), c + Vector2(3.0, 6.0), rim, 1.0)

func _draw_glow() -> void:
	if e == null or e.dead:
		return
	var tex := U.glow_tex()
	var f := float(e.face)
	var head := Vector2(f * 3.0, -27.0)
	var angry := e.state == "windup" or e.state == "dive"
	var col := Color(2.4, 0.3, 0.2) if angry else Color(1.7, 0.4, 1.1)
	for k in 2:
		var ep := head + Vector2(f * (0.5 + 4.6 * float(k)), -1.0)
		var r := 5.5 if angry else 4.2
		glow.draw_texture_rect(tex, Rect2(ep.x - r, ep.y - r, r * 2.0, r * 2.0), false, Color(col.r, col.g, col.b, 0.95))
	glow.draw_texture_rect(tex, Rect2(-40.0, -57.0, 80.0, 80.0), false, Color(col.r * 0.4, col.g * 0.4, col.b * 0.4, 0.22))
