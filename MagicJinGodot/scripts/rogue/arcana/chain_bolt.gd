class_name ChainBolt
extends Node2D
# Arcano: un fulmine salta fra i nemici vicini. Il nodo disegna le saette che svaniscono.

const LIFE := 0.42

var g: Game
var t := 0.0
var dead := false
var pts: Array = []           # punti della catena

static func cast(game: Game, w: Witch) -> void:
	var n := ChainBolt.new()
	n.g = game
	n.z_index = Cfg.Z_PROJ + 1
	n.material = U.add_mat()
	var from := w.hand()
	n.pts = [from]
	var taken := {}
	var cur := from
	var reach := 720.0
	for i in 5 + Arcana.level(game):
		var best = null
		var bd := reach
		for e in game.enemies:
			if e.dead or e.untargetable or taken.has(e) or e.state == "dormant" or e.rise > 0.0:
				continue
			var d: float = (e.mid() - cur).length()
			if i == 0 and signf(e.mid().x - from.x) != signf(w.aim.x) and d > 200.0:
				d += 500.0                      # il primo bersaglio di preferenza davanti
			if d < bd:
				bd = d
				best = e
		if best == null:
			break
		taken[best] = true
		cur = best.mid()
		n.pts.append(cur)
		best.hurt(Arcana.dmg(game, 6.0), {"from_x": from.x, "kb": 0.3, "stun": 0.7, "spirit": true})
		Fx.I.pulse(cur, 190.0, 0.25, Color(0.55, 0.75, 1.0), 1.8, true)
		Fx.I.burst(cur, 10, {"speed": [150.0, 520.0], "life": [0.15, 0.4], "size": [4.0, 9.0], "colors": [Color.WHITE, Color(0.6, 0.8, 1.0)]})
		reach = 420.0
	if n.pts.size() == 1:                       # nessun bersaglio: la saetta si scarica a vuoto
		n.pts.append(from + w.aim * 460.0)
	game.world.add_child(n)
	game.traps.append(n)
	Sfx.play("thunder", 0.45, 1.8)
	Sfx.play("arcane_big", 0.7, 1.3)
	Fx.I.shake(12.0, 0.25)
	Fx.I.flash(Color(0.7, 0.82, 1.0), 0.25)

func tick(dt: float) -> void:
	t += dt
	if t > LIFE:
		dead = true
	Redraw.req_always(self)

func _draw() -> void:
	var a := clampf(1.0 - t / LIFE, 0.0, 1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(t * 30.0) * 31 + pts.size()
	for i in pts.size() - 1:
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[i + 1]
		var line := PackedVector2Array([p0])
		var side := (p1 - p0).orthogonal().normalized()
		var steps := maxi(3, int(p0.distance_to(p1) / 40.0))
		for k in range(1, steps):
			line.append(p0.lerp(p1, float(k) / float(steps)) + side * rng.randf_range(-22.0, 22.0))
		line.append(p1)
		draw_polyline(line, Color(0.35, 0.5, 1.2, 0.35 * a), 18.0)
		draw_polyline(line, Color(0.9, 1.3, 2.6, 0.9 * a), 6.0)
		draw_polyline(line, Color(2.8, 3.0, 3.4, a), 2.2)
		draw_texture_rect(U.glow_tex(), Rect2(p1.x - 46.0, p1.y - 46.0, 92.0, 92.0), false, Color(0.7, 0.9, 2.0, 0.8 * a))
