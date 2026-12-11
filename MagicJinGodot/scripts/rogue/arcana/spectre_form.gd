class_name SpectreForm
extends Node2D
# Arcano: la strega diventa uno spettro per qualche secondo: intoccabile, veloce, brucia chi attraversa.

var g: Game
var t := 0.0
var dead := false
var dur := 3.5
var hit_t := {}

static func cast(game: Game, w: Witch) -> void:
	var s := SpectreForm.new()
	s.g = game
	s.dur = 3.0 + 0.6 * float(Arcana.level(game))
	s.z_index = Cfg.Z_PLAYER - 1
	s.material = U.add_mat()
	w.spectre_t = s.dur
	game.world.add_child(s)
	game.traps.append(s)
	Sfx.play("whisper", 1.0, 0.7)
	Sfx.play("dash", 1.0, 0.6)
	Fx.I.pulse(w.mid(), 420.0, 0.6, Color(0.45, 1.0, 0.75), 1.8, true)
	Fx.I.flash(Color(0.4, 1.0, 0.75), 0.25)

func tick(dt: float) -> void:
	t += dt
	var w := g.player
	position = w.mid()
	if t > dur or w.dead:
		dead = true
		w.spectre_t = 0.0
		return
	w.spectre_t = dur - t
	w.inv = maxf(w.inv, 0.1)
	for k in hit_t.keys():
		hit_t[k] = float(hit_t[k]) - dt
		if hit_t[k] <= 0.0:
			hit_t.erase(k)
	for e in g.enemies:
		if e.dead or e.untargetable or e.state == "dormant" or hit_t.has(e):
			continue
		if e.rect().grow(14.0).intersects(w.rect()):
			hit_t[e] = 0.45
			e.hurt(Arcana.dmg(g, 3.0), {"from_x": w.b.x - float(w.face) * 30.0, "kb": 0.8, "stun": 0.3, "burn": 1.5, "spirit": true})
	if randf() < dt * 45.0:
		Fx.I.add_l.spawn(position + Vector2(randf_range(-26, 26), randf_range(-50, 46)), Vector2(randf_range(-30, 30), randf_range(-120, -20)), randf_range(0.4, 0.8), randf_range(7.0, 14.0), 2.0, Color(0.5, 1.8, 1.2, 0.8), Color(0.2, 0.8, 0.6, 0.0), 0.0, 0.0, 0, false)
	Redraw.req_always(self)

func _draw() -> void:
	var k := 0.8 + 0.2 * sin(t * 13.0)
	draw_texture_rect(U.glow_tex(), Rect2(-90.0, -110.0, 180.0, 220.0), false, Color(0.3, 1.0, 0.65, 0.4 * k))
	for i in 3:
		var a := t * 5.0 + float(i) * TAU / 3.0
		draw_arc(Vector2.ZERO, 54.0 + 8.0 * float(i), a, a + 1.7, 14, Color(0.8, 2.2, 1.6, 0.7), 2.4)
