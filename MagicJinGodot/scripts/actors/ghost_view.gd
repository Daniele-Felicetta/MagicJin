class_name GhostView
extends Node2D
# Aspetto dello spettro piangente: cappuccio, maschera pallida, coda di nebbia e braccia che si protendono.

var e: Ghost
var tt := randf() * 10.0
var open := 0.0              # bocca aperta (urlo)
var glow: Node2D

func _ready() -> void:
	glow = Node2D.new()
	glow.material = U.add_mat()
	glow.draw.connect(_draw_glow)
	add_child(glow)

func tick_view(dt: float) -> void:
	tt += dt
	var st := e.state
	open = U.damp(open, 1.0 if st == "windup" else (0.55 if st == "lunge" else 0.0), 12.0, dt)
	Redraw.req_lazy(self)
	Redraw.req_lazy(glow, self)

# piu' nitido vicino alla strega o quando attacca, quasi svanito da lontano
func _alpha() -> float:
	var d := e.mid().distance_to(e.g.player.mid())
	var a := clampf(1.2 - d / 950.0, 0.5, 1.0)
	if e.state == "windup" or e.state == "lunge":
		a = 1.0
	return a

func _draw() -> void:
	if e == null or e.dead:
		return
	var f := float(e.face)
	var a := _alpha()
	var cc := Vector2(0.0, -50.0)
	var sh := sin(tt * 55.0) * 2.5 if e.state == "windup" else 0.0
	var fl := clampf(e.flash / 0.1, 0.0, 1.0) + clampf(e.flash_shield / 0.1, 0.0, 1.0) * 0.4
	var cloak := Color(0.09 + fl * 0.6, 0.11 + fl * 0.6, 0.18 + fl * 0.6, 0.94 * a)
	# coda di nebbia
	var pts := PackedVector2Array()
	for i in 9:
		var u := float(i) / 8.0
		pts.append(cc + Vector2(sin(tt * 3.2 + u * 5.0) * (6.0 + u * 20.0) - f * u * 30.0 + sh, 14.0 + u * 120.0))
	U.ribbon(self, pts, 62.0, 4.0, Color(0.32, 0.44, 0.58, 0.7 * a), Color(0.25, 0.4, 0.6, 0.0))
	# braccia che si protendono verso la preda
	var reach := 30.0 + open * 40.0 + (22.0 if e.state == "lunge" else 0.0)
	for s in [-1.0, 1.0]:
		var base := cc + Vector2(float(s) * 18.0, -6.0)
		var hand := base + Vector2(f * reach, -8.0 + float(s) * 9.0 + sin(tt * 4.0 + float(s)) * 5.0)
		var mid := (base + hand) * 0.5 + Vector2(0.0, 14.0)
		U.ribbon(self, PackedVector2Array([base, mid, hand]), 10.0, 3.0, Color(0.55, 0.68, 0.75, 0.85 * a), Color(0.7, 0.85, 0.9, 0.75 * a))
		for k in 3:
			draw_line(hand, hand + Vector2(f * 14.0, (float(k) - 1.0) * 9.0), Color(0.8, 0.92, 0.95, 0.8 * a), 1.8)
	# mantello e cappuccio
	var body := PackedVector2Array([cc + Vector2(sh, -46.0), cc + Vector2(24.0 + sh, -34.0), cc + Vector2(32.0, -4.0), cc + Vector2(38.0, 22.0), cc + Vector2(14.0, 14.0), cc + Vector2(0.0, 26.0), cc + Vector2(-14.0, 14.0), cc + Vector2(-38.0, 22.0), cc + Vector2(-32.0, -4.0), cc + Vector2(-24.0 + sh, -34.0)])
	draw_colored_polygon(body, cloak)
	draw_colored_polygon(PackedVector2Array([cc + Vector2(f * 18.0 + sh, -34.0), cc + Vector2(-f * 12.0 + sh, -66.0), cc + Vector2(-f * 22.0 + sh, -30.0)]), cloak)
	draw_polyline(PackedVector2Array([cc + Vector2(-f * 12.0 + sh, -66.0), cc + Vector2(f * 18.0 + sh, -34.0), cc + Vector2(f * 26.0, -4.0)]), Color(0.45, 0.8, 0.9, 0.5 * a), 1.6)
	# maschera pallida, occhiaie e bocca
	draw_circle(cc + Vector2(f * 4.0 + sh, -24.0), 19.0, Color(0.03, 0.04, 0.07, 0.95 * a))
	draw_circle(cc + Vector2(f * 5.0 + sh, -23.0), 14.5, Color(0.72 + fl * 0.3, 0.84 + fl * 0.2, 0.86, 0.92 * a))
	for k in 2:
		draw_circle(cc + Vector2(f * (1.5 + 10.0 * float(k)) + sh, -27.0), 4.2, Color(0.02, 0.03, 0.05, a))
	var mp := PackedVector2Array()
	for i in 10:
		var an := TAU * float(i) / 10.0
		mp.append(cc + Vector2(f * 7.0 + sh + cos(an) * (3.5 + open * 3.0), -10.0 + open * 3.0 + sin(an) * (2.0 + open * 10.0)))
	draw_colored_polygon(mp, Color(0.01, 0.01, 0.03, 0.95 * a))

func _draw_glow() -> void:
	if e == null or e.dead:
		return
	var f := float(e.face)
	var a := _alpha()
	var cc := Vector2(0.0, -50.0)
	var tex := U.glow_tex()
	var angry := e.state == "windup" or e.state == "lunge"
	var col := Color(1.9, 0.3, 0.25) if angry else Color(0.4, 1.6, 1.4)
	glow.draw_texture_rect(tex, Rect2(cc.x - 90.0, cc.y - 90.0, 180.0, 180.0), false, Color(0.3, 0.7, 0.9, 0.16 * a))
	var fl := 0.85 + 0.15 * sin(tt * 11.0)
	for k in 2:
		var ep := cc + Vector2(f * (1.5 + 10.0 * float(k)), -27.0)
		var r := 6.0 * fl
		glow.draw_texture_rect(tex, Rect2(ep.x - r * 2.2, ep.y - r * 2.2, r * 4.4, r * 4.4), false, Color(col.r, col.g, col.b, 0.3 * a))
		glow.draw_texture_rect(tex, Rect2(ep.x - r, ep.y - r, r * 2.0, r * 2.0), false, Color(col.r, col.g, col.b, 0.95 * a))
	if open > 0.2:
		var mp := cc + Vector2(f * 7.0, -9.0)
		glow.draw_texture_rect(tex, Rect2(mp.x - 16.0, mp.y - 16.0, 32.0, 32.0), false, Color(0.7, 1.4, 1.6, 0.5 * open * a))
