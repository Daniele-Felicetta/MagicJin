class_name BossProj
extends RefCounted
# Proiettili dei boss: lapidi lanciate, globi spettrali che inseguono un poco, schegge d'osso, teschi dal soffitto.

static func shoot(g: Game, kind: String, pos: Vector2, vel: Vector2) -> Proj:
	var p := Proj.new()
	var o := {"shootable": kind != "shard"}
	var r := 16.0
	var life := 4.0
	match kind:
		"stone":
			o["grav"] = 1250.0
			r = 24.0
		"orb":
			r = 18.0
			life = 4.5
		"shard":
			r = 11.0
			life = 2.4
		"drop":
			o["grav"] = 640.0
			r = 17.0
		"tear":
			o["grav"] = 560.0
			r = 14.0
	p.setup(g, kind, false, pos, vel, r, 1, life, o)
	g.add_proj(p)
	return p

# i globi curvano piano verso la strega nel primo secondo e mezzo
static func steer(p: Proj, dt: float) -> void:
	if p.t > 1.5:
		return
	var want := (p.g.player.mid() - p.position).angle()
	var cur := p.vel.angle()
	var na := cur + clampf(U.ang_diff(cur, want), -0.9 * dt, 0.9 * dt)
	p.vel = Vector2.from_angle(na) * p.vel.length()

static func draw(p: Proj) -> void:
	var tex := U.glow_tex()
	var r := p.r
	match p.kind:
		"stone":                                   # una piccola lapide che rotea
			p.draw_set_transform(Vector2.ZERO, p.t * 7.0 * signf(p.vel.x + 0.01), Vector2.ONE)
			p.draw_rect(Rect2(-r * 0.7, -r * 0.5, r * 1.4, r * 1.35), Color(0.38, 0.38, 0.47))
			p.draw_circle(Vector2(0.0, -r * 0.5), r * 0.7, Color(0.38, 0.38, 0.47))
			p.draw_line(Vector2(-r * 0.3, -r * 0.35), Vector2(r * 0.3, -r * 0.35), Color(0.15, 0.14, 0.2), 3.0)
			p.draw_line(Vector2(0.0, -r * 0.6), Vector2(0.0, r * 0.3), Color(0.15, 0.14, 0.2), 3.0)
			p.draw_line(Vector2(-r * 0.7, -r * 0.5), Vector2(-r * 0.7, r * 0.8), Color(0.6, 0.62, 0.75), 2.0)
			p.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"orb":
			var fl := 0.9 + 0.1 * sin(p.t * 23.0 + p.seed_v)
			p.draw_texture_rect(tex, Rect2(-r * 3.0, -r * 3.0, r * 6.0, r * 6.0), false, Color(0.35, 0.5, 1.2, 0.45 * fl))
			p.draw_texture_rect(tex, Rect2(-r * 1.4, -r * 1.4, r * 2.8, r * 2.8), false, Color(1.1, 1.2, 2.4, 0.95))
			p.draw_circle(Vector2.ZERO, r * 0.45, Color(2.4, 2.6, 3.0))
			for i in 3:
				var a := p.t * 5.0 + float(i) * TAU / 3.0
				p.draw_circle(Vector2.from_angle(a) * r * 1.15, 3.0, Color(1.2, 1.6, 2.8, 0.9))
		"shard":
			p.draw_set_transform(Vector2.ZERO, p.vel.angle(), Vector2.ONE)
			BoneArt.tri(p, Vector2(-r * 2.0, -r * 0.45), Vector2(-r * 2.0, r * 0.45), Vector2(r * 1.5, 0.0), Color(0.88, 0.85, 0.72))
			p.draw_line(Vector2(-r * 3.4, 0.0), Vector2(-r * 2.0, 0.0), Color(0.5, 1.0, 0.7, 0.5), 3.0)
			p.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"drop":                                    # teschio che cade, con la scia
			p.draw_texture_rect(tex, Rect2(-r * 2.0, -r * 4.0, r * 4.0, r * 5.0), false, Color(0.3, 0.9, 0.55, 0.35))
			BoneArt.skull(p, Vector2.ZERO, r / 22.0, 0.3, sin(p.t * 4.0 + p.seed_v) * 0.5)
		"tear":                                    # una lacrima pallida della Dama
			p.draw_set_transform(Vector2.ZERO, p.vel.angle(), Vector2.ONE)
			p.draw_texture_rect(tex, Rect2(-r * 4.0, -r * 1.4, r * 5.4, r * 2.8), false, Color(0.35, 0.55, 1.3, 0.45))
			BoneArt.tri(p, Vector2(-r * 1.9, 0.0), Vector2(0.0, -r * 0.55), Vector2(0.0, r * 0.55), Color(0.6, 0.8, 1.8, 0.9))
			p.draw_circle(Vector2.ZERO, r * 0.55, Color(1.2, 1.5, 2.4))
			p.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
