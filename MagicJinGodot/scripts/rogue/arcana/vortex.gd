class_name Vortex
extends Node2D
# Arcano: un gorgo d'ossa risucchia i nemici per qualche secondo e poi esplode.

const PULL := 2.4

var g: Game
var t := 0.0
var dead := false
var radius := 380.0
var light: PointLight2D

static func cast(game: Game, w: Witch) -> void:
	var pos := w.chest() + w.aim * 300.0
	var bd := 520.0
	for e in game.enemies:                                    # si apre sul nemico davanti, se c'e'
		if e.dead or e.untargetable:
			continue
		var d: Vector2 = e.mid() - w.chest()
		if d.length() < bd and d.dot(w.aim) > 0.0:
			bd = d.length()
			pos = e.mid() + Vector2(0.0, -30.0)
	if game.level.solid_px(pos.x, pos.y):
		pos = w.chest() + w.aim * 80.0
	var n := Vortex.new()
	n.g = game
	n.position = pos
	n.radius = 360.0 + 30.0 * float(Arcana.level(game))
	n.z_index = Cfg.Z_PROJ
	n.material = U.add_mat()
	var l := PointLight2D.new()
	l.texture = U.light_tex()
	l.color = Color(0.6, 0.35, 1.0)
	l.texture_scale = 5.0
	l.height = 130.0
	n.add_child(l)
	n.light = l
	game.world.add_child(n)
	game.traps.append(n)
	Sfx.play("summon", 0.9, 0.6)

func tick(dt: float) -> void:
	t += dt
	light.energy = 0.6 + t * 0.7
	for e in g.enemies:
		if e.dead or e.untargetable or e.state == "dormant":
			continue
		var d: Vector2 = position - e.mid()
		var dist := d.length()
		if dist > radius or dist < 8.0:
			continue
		var heavy: float = 0.12 if e is BossBase else 1.0
		var s := minf(dist, (340.0 + 500.0 * (1.0 - dist / radius)) * dt) * heavy
		var step := d / dist * s
		if not g.level.solid_px(e.b.x + step.x + signf(step.x) * e.b.w * 0.5, e.mid().y):
			e.b.x += step.x
		e.b.vy = minf(e.b.vy, d.y * 5.0 * heavy)
		if heavy >= 1.0:
			e.stun = maxf(e.stun, 0.1)
	for q in g.projs:
		if not q.owner_p and not q.dead and q.position.distance_to(position) < radius * 0.5:
			q.shot()
	if randf() < dt * 60.0:
		var a := randf() * TAU
		var r := randf_range(radius * 0.4, radius)
		Fx.I.add_l.spawn(position + Vector2.from_angle(a) * r, -Vector2.from_angle(a + 0.9) * r * 2.2, 0.38, 7.0, 2.0, Color(1.3, 0.8, 2.4, 0.9), Color(0.5, 0.3, 1.0, 0.0), 0.0, 0.0, 0, false)
	if t >= PULL:
		_burst()
	Redraw.req_always(self)

func _burst() -> void:
	dead = true
	Sfx.play("boom")
	Sfx.play("rattle")
	Fx.I.shake(24.0, 0.5)
	Fx.I.freeze(0.06)
	Fx.I.pulse(position, 640.0, 0.6, Color(0.65, 0.4, 1.0), 2.6, true)
	Fx.I.x.ring(position, 290.0, 0.4, Color(2.0, 1.2, 2.8, 1.0))
	Fx.I.burst(position, 60, {"speed": [200.0, 900.0], "life": [0.4, 1.1], "size": [6.0, 18.0], "colors": [Color(0.9, 0.75, 1.0), Color(0.6, 0.35, 1.0), Color(0.95, 0.9, 0.8)], "drag": 1.8})
	Boons.hit_area(g, position, 250.0, Arcana.dmg(g, 9.0), 0.0, true)

func _draw() -> void:
	var k := clampf(t / 0.3, 0.0, 1.0)
	var tex := U.glow_tex()
	draw_texture_rect(tex, Rect2(-110.0 * k, -110.0 * k, 220.0 * k, 220.0 * k), false, Color(0.45, 0.2, 1.0, 0.7))
	draw_circle(Vector2.ZERO, 20.0 * k + 8.0 * t, Color(0.02, 0.0, 0.05, 0.85))
	for i in 5:
		var r := (36.0 + float(i) * 22.0) * k
		var a := -t * (9.0 - float(i)) + float(i) * 1.3
		draw_arc(Vector2.ZERO, r, a, a + 2.6, 22, Color(1.4, 0.9, 2.6, 0.85 - float(i) * 0.12), 4.0)
	for i in 8:
		var a := t * 5.0 + float(i) * TAU / 8.0
		var r := 70.0 + 40.0 * sin(t * 3.0 + float(i))
		var p := Vector2(cos(a) * r, sin(a) * r * 0.55)
		draw_line(p - Vector2.from_angle(a) * 9.0, p + Vector2.from_angle(a) * 9.0, Color(0.95, 0.9, 0.78, 0.9), 4.0)
