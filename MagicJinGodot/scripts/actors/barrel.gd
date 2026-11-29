class_name Barrel
extends Node2D
# Barile di polvere nera: se una magia lo colpisce la miccia si accende e dopo un istante esplode.
# L'esplosione ferisce chi sta intorno (nemici, scudi compresi, e anche la strega), accende i barili vicini
# e fa saltare i muri incrinati.

const R := 210.0            # raggio del danno
const R_WALL := 300.0       # raggio entro cui saltano i muri incrinati
const FUSE := 0.55

var g: Game
var lit := false
var fuse := 0.0
var dead := false
var t := randf() * 10.0
var glow: Node2D

func setup(game: Game, feet: Vector2) -> void:
	g = game
	position = feet
	z_index = Cfg.Z_PROP + 2
	glow = Node2D.new()
	glow.material = U.add_mat()
	glow.z_index = 1
	glow.draw.connect(_draw_glow)
	add_child(glow)

# il barile e' grande (disegnato a scala 1,2) e la zona sensibile e' generosa: un colpo orizzontale a altezza del petto lo prende
func rect() -> Rect2:
	return Rect2(position.x - 27.0, position.y - 76.0, 54.0, 76.0)

func center() -> Vector2:
	return position + Vector2(0.0, -36.0)

func ignite(time: float = FUSE) -> void:
	if lit or dead:
		return
	lit = true
	fuse = time
	Sfx.play("fuse", 0.8)

func tick(dt: float) -> void:
	t += dt
	if not lit:
		return
	fuse -= dt
	if randf() < dt * 60.0:
		var tip := position + Vector2(2.4, -94.0)
		Fx.I.add_l.spawn(tip, Vector2(randf_range(-90.0, 90.0), randf_range(-220.0, -60.0)), randf_range(0.15, 0.4), randf_range(4.0, 8.0), 1.0, Color(2.0, 1.4, 0.6, 1.0), Color(1.0, 0.3, 0.05, 0.0), 0.0, 0.0, 0, false)
	Redraw.req(self)
	Redraw.req(glow)
	if fuse <= 0.0:
		explode()

func explode() -> void:
	dead = true
	var c := center()
	Sfx.play("boom", 1.0, 0.85)
	Fx.I.shake(22.0, 0.4)
	Fx.I.flash(Color(1.0, 0.8, 0.5), 0.3)
	Fx.I.pulse(c, 620.0, 0.5, Color(1.0, 0.6, 0.2), 2.6, true)
	Fx.I.burst(c, 34, {"speed": [160.0, 760.0], "life": [0.25, 0.7], "size": [12.0, 34.0], "colors": [Color(1.0, 0.95, 0.7), Color(1.0, 0.7, 0.2), Color(1.0, 0.42, 0.12)], "drag": 3.0, "grav": -100.0})
	Fx.I.burst(c, 18, {"speed": [120.0, 620.0], "life": [0.4, 1.0], "size": [4.0, 9.0], "colors": [Color(1.0, 0.7, 0.2), Color(1.0, 0.35, 0.1)], "grav": 560.0, "kind": 1, "coll": true})
	Fx.I.burst(c, 12, {"speed": [60.0, 380.0], "life": [0.6, 1.2], "size": [8.0, 18.0], "colors": [Color(0.34, 0.2, 0.1), Color(0.22, 0.13, 0.07)], "add": false, "grav": 1300.0, "coll": true, "end": 0.6})
	Fx.I.burst(c, 10, {"speed": [40.0, 200.0], "life": [0.9, 1.8], "size": [30.0, 70.0], "colors": [Color(0.12, 0.09, 0.14, 0.6)], "add": false, "grav": -110.0, "drag": 1.5, "end": 1.8})
	for e in g.enemies:
		if e.dead or e.untargetable or e.rise > 0.0 or e.state == "dormant":
			continue
		var d: float = ((e.mid() as Vector2) - c).length()
		var reach: float = R + float(e.b.w) * 0.5
		if d > reach:
			continue
		var f := 1.0 - 0.45 * d / reach
		e.hurt(maxi(2, roundi(5.0 * f)), {"from_x": c.x, "kb": 1.2 + f, "pierce": true, "burn": 2.6, "stun": 0.45})
	var p := g.player
	if not p.dead and (p.mid() - c).length() < R:
		p.hurt(1, c.x)
	for b in g.barrels:
		if b != self and not b.dead and not b.lit and (b.center() - c).length() < R:
			b.ignite(0.22)
	g.level.open_secrets_near(c, R_WALL)

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.2, 1.2))
	var h := 58.0
	var n := 10
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in n + 1:
		var k := sin(PI * float(i) / float(n))
		var y := -h + h * float(i) / float(n)
		left.append(Vector2(-(17.0 + 5.0 * k), y))
		right.append(Vector2(17.0 + 5.0 * k, y))
	var body := PackedVector2Array()
	body.append_array(left)
	for i in range(n, -1, -1):
		body.append(right[i])
	draw_colored_polygon(body, Color(0.30, 0.18, 0.10))
	# doghe
	for j in [-0.62, -0.2, 0.2, 0.62]:
		var pl := PackedVector2Array()
		for i in n + 1:
			var k := sin(PI * float(i) / float(n))
			pl.append(Vector2(float(j) * (17.0 + 5.0 * k), -h + h * float(i) / float(n)))
		draw_polyline(pl, Color(0.14, 0.08, 0.05, 0.9), 1.6)
	draw_polyline(PackedVector2Array([left[2] + Vector2(3, 0), left[5] + Vector2(3, 0), left[8] + Vector2(3, 0)]), Color(0.52, 0.34, 0.18, 0.55), 2.0)
	# cerchi di ferro
	for hi in [2, 5, 8]:
		var y2: float = left[hi].y
		var x2: float = -left[hi].x
		draw_line(Vector2(-x2 - 1.0, y2), Vector2(x2 + 1.0, y2), Color(0.12, 0.12, 0.16), 5.0)
		draw_line(Vector2(-x2, y2 - 1.5), Vector2(x2, y2 - 1.5), Color(0.42, 0.42, 0.52, 0.8), 1.2)
	# coperchio
	draw_colored_polygon(WitchArt.ellipse(Vector2(0.0, -h), 17.0, 5.0, 18), Color(0.2, 0.12, 0.07))
	draw_polyline(WitchArt.ellipse(Vector2(0.0, -h), 17.0, 5.0, 18), Color(0.4, 0.28, 0.16), 1.4)
	# teschio dipinto con le tibie incrociate: polvere nera
	var sk := Vector2(0.0, -31.0)
	draw_line(sk + Vector2(-9.0, 9.0), sk + Vector2(9.0, -3.0), Color(0.78, 0.74, 0.6), 2.2)
	draw_line(sk + Vector2(-9.0, -3.0), sk + Vector2(9.0, 9.0), Color(0.78, 0.74, 0.6), 2.2)
	draw_circle(sk + Vector2(0.0, -2.0), 6.4, Color(0.84, 0.8, 0.66))
	draw_rect(Rect2(sk.x - 3.4, sk.y + 2.0, 6.8, 4.2), Color(0.84, 0.8, 0.66))
	draw_circle(sk + Vector2(-2.4, -2.4), 1.7, Color(0.1, 0.06, 0.05))
	draw_circle(sk + Vector2(2.4, -2.4), 1.7, Color(0.1, 0.06, 0.05))
	# miccia
	draw_polyline(PackedVector2Array([Vector2(0.0, -h), Vector2(3.0, -66.0), Vector2(-2.0, -72.0), Vector2(2.0, -78.0)]), Color(0.55, 0.45, 0.3), 2.6)
	if lit:
		var fl := 0.5 + 0.5 * sin(t * (16.0 + 34.0 * (1.0 - clampf(fuse / FUSE, 0.0, 1.0))))
		draw_colored_polygon(body, Color(1.0, 0.55, 0.25, 0.5 * fl))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_glow() -> void:
	var tex := U.glow_tex()
	var tip := Vector2(2.4, -94.0)
	var a := 0.22 + 0.1 * sin(t * 3.0)
	if lit:
		var k := 1.0 - clampf(fuse / FUSE, 0.0, 1.0)
		a = 0.6 + 0.4 * sin(t * 40.0)
		var r := 46.0 + 40.0 * k
		glow.draw_texture_rect(tex, Rect2(-r, -36.0 - r, r * 2.0, r * 2.0), false, Color(1.0, 0.45, 0.15, 0.25 + 0.3 * k))
	glow.draw_texture_rect(tex, Rect2(tip.x - 10.0, tip.y - 10.0, 20.0, 20.0), false, Color(2.0, 1.2, 0.5, a))
	glow.draw_texture_rect(tex, Rect2(tip.x - 4.0, tip.y - 4.0, 8.0, 8.0), false, Color(3.0, 2.6, 2.0, a))
