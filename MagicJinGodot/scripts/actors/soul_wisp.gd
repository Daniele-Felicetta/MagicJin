class_name SoulWisp
extends RefCounted
# Anime erranti: fuochi fatui che attraversano i muri e inseguono i nemici piu' vicini, uno ciascuno.
# Superano gli scudi e a ogni colpo restituiscono un po' di anima alla strega.

const RANGE := 1100.0       # raggio entro cui cercano un bersaglio
const MANA_BACK := 4.0

# nemici bersagliabili ordinati per distanza da un punto: [[distanza, nemico], ...]
static func targets(g: Game, from: Vector2, maxd: float) -> Array:
	var a: Array = []
	for e in g.enemies:
		if e.dead or e.untargetable or e.rise > 0.0 or e.state == "dormant":
			continue
		var d: float = ((e.mid() as Vector2) - from).length()
		if d <= maxd:
			a.append([d, e])
	a.sort_custom(func(x, y): return x[0] < y[0])
	return a

static func tick(p: Proj, dt: float) -> void:
	if not (is_instance_valid(p.target) and not p.target.dead) and p.t > 0.12:
		p.target = null
		var tl := targets(p.g, p.position, RANGE)
		if not tl.is_empty():
			p.target = tl[0][1]
	var sp := minf(p.vel.length() + 1700.0 * dt, 1000.0)
	if p.target != null:
		var to: Vector2 = (p.target.mid() as Vector2) - p.position
		sp = minf(sp, maxf(380.0, to.length() * 6.0))          # vicino al bersaglio rallenta: niente giri a vuoto
		var cur := p.vel.angle()
		var turn := (8.0 if p.t > 0.3 else 2.2) * dt            # prima volano larghe, poi si lanciano
		p.vel = Vector2.from_angle(cur + clampf(U.ang_diff(cur, to.angle()), -turn, turn)) * sp
	else:
		p.vel = p.vel * maxf(0.0, 1.0 - 1.6 * dt) + Vector2(0.0, -140.0) * dt   # senza bersaglio si disperdono verso l'alto
	p.position += p.vel * dt
	# ogni anima colpisce solo la propria vittima: gli altri scheletri li attraversa
	if p.target != null and U.rect_circle((p.target.rect() as Rect2), p.position, p.r):
		hit(p, p.target)
		return
	p.tail_acc += dt
	if p.tail_acc >= 0.02:
		p.tail_acc = 0.0
		p.tail.push_front(p.position)
		if p.tail.size() > 14:
			p.tail.pop_back()
	p._trail(dt)
	Redraw.req(p)

static func hit(p: Proj, e) -> void:
	var dir := U.sgn(p.vel.x)
	if dir == 0.0:
		dir = 1.0
	var res: String = e.hurt(p.dmg, {"from_x": p.position.x - dir * 48.0, "kb": 0.7, "pierce": true, "stun": 0.3})
	p.g.player.add_mana(MANA_BACK)
	Sfx.play("soul_hit")
	Fx.I.burst(p.position, 10, {"speed": [100.0, 420.0], "life": [0.2, 0.5], "size": [6.0, 14.0], "colors": [Color(0.85, 1.0, 0.9), Color(0.3, 1.0, 0.6), Color(0.1, 0.7, 0.4)]})
	Fx.I.pulse(p.position, 190.0, 0.18, Color(0.3, 1.0, 0.6), 1.2)
	if res == "kill":
		Fx.I.freeze(0.04)
	p.dead = true

static func draw(p: Proj) -> void:
	var tex := U.glow_tex()
	var fl := 0.9 + 0.1 * sin(p.t * 24.0 + p.seed_v)
	var n := p.tail.size()
	for i in n:
		var k := 1.0 - float(i) / float(n)
		var q: Vector2 = (p.tail[i] as Vector2) - p.position
		var rr := p.r * (0.35 + 0.8 * k)
		p.draw_texture_rect(tex, Rect2(q.x - rr, q.y - rr, rr * 2.0, rr * 2.0), false, Color(0.25, 1.0, 0.55, 0.5 * k * k))
	var r := p.r * fl
	p.draw_texture_rect(tex, Rect2(-r * 3.0, -r * 3.0, r * 6.0, r * 6.0), false, Color(0.15, 0.9, 0.45, 0.4))
	p.draw_texture_rect(tex, Rect2(-r * 1.5, -r * 1.5, r * 3.0, r * 3.0), false, Color(0.7, 2.0, 1.2, 0.95))
	p.draw_texture_rect(tex, Rect2(-r * 0.7, -r * 0.7, r * 1.4, r * 1.4), false, Color(2.6, 3.0, 2.6, 1.0))
	for i in 2:
		var a := p.t * 9.0 + float(i) * PI + p.seed_v
		var q2 := Vector2.from_angle(a) * r * 1.3
		p.draw_texture_rect(tex, Rect2(q2.x - 5.0, q2.y - 5.0, 10.0, 10.0), false, Color(0.5, 2.0, 1.2, 0.8))
