class_name Proj
extends Node2D
# Proiettile: magie della strega (fuoco, energia viola) e colpi dei nemici (freccia, teschio, onda).

var g: Game
var kind := "fire"
var owner_p := true            # true = della strega
var vel := Vector2.ZERO
var r := 16.0
var dmg := 1
var life := 2.0
var grav := 0.0
var pierce := 0
var power := 0.0
var shootable := false
var dead := false
var t := 0.0
var acc := 0.0
var hit_set := {}
var light: PointLight2D
var seed_v := randf() * 100.0
var target = null              # anime erranti: nemico inseguito
var tail: Array = []           # anime erranti: scia di posizioni recenti
var tail_acc := 0.0

func setup(game: Game, k: String, from_player: bool, pos: Vector2, v: Vector2, radius: float, damage: int, lifetime: float, o: Dictionary = {}) -> void:
	g = game
	kind = k
	owner_p = from_player
	position = pos
	vel = v
	r = radius
	dmg = damage
	life = lifetime
	grav = o.get("grav", 0.0)
	pierce = o.get("pierce", 0)
	power = o.get("power", 0.0)
	shootable = o.get("shootable", false)
	z_index = Cfg.Z_PROJ
	if kind == "bullet" or kind == "tear":
		material = U.add_mat()
	elif kind != "arrow" and kind != "stone" and kind != "shard" and kind != "drop":
		material = U.add_mat()
		light = PointLight2D.new()
		light.texture = U.light_tex()
		light.height = 140.0
		light.shadow_enabled = false
		match kind:
			"fire":
				light.color = Color(1.0, 0.52, 0.16)
				light.energy = 1.5
				light.texture_scale = 3.2
			"arcane":
				light.color = Color(0.68, 0.36, 1.0)
				light.energy = 1.4 + power
				light.texture_scale = 3.0 + power * 2.5
			"orb":
				light.color = Color(0.55, 0.65, 1.0)
				light.energy = 1.2
				light.texture_scale = 2.6
			_:
				light.color = Color(0.3, 1.0, 0.55)
				light.energy = 1.1
				light.texture_scale = 2.6
		add_child(light)

func tick(dt: float) -> void:
	t += dt
	life -= dt
	if life <= 0.0:
		_expire()
		return
	if kind == "soul":
		SoulWisp.tick(self, dt)
		return
	if kind == "skull":
		_steer(dt)
	elif kind == "orb":
		BossProj.steer(self, dt)
	var n := maxi(1, ceili(vel.length() * dt / 16.0))
	for i in n:
		if dead:
			break
		position += vel * dt / float(n)
		if g.level.solid_px(position.x, position.y):
			_on_world()
			break
		if kind == "wave" and not g.level.ground_at(floori(position.x / 64.0), floori((position.y + 32.0) / 64.0)):
			dead = true
			break
		_collide()
	vel.y += grav * dt
	if not dead:
		_trail(dt)
		if light != null:
			light.energy *= 1.0
		Redraw.req(self)

func _collide() -> void:
	if owner_p:
		for e in g.enemies:
			if e.dead or e.untargetable or hit_set.has(e) or (e.ethereal and kind == "fire"):
				continue
			if U.rect_circle(e.rect(), position, r):
				hit_set[e] = true
				_hit_enemy(e)
				if dead:
					return
		for br in g.barrels:
			if not br.dead and not br.lit and U.rect_circle(br.rect(), position, r):
				br.ignite()
				if kind == "fire":
					_explode()
					return
		for q in g.projs:
			if not q.owner_p and q.shootable and not q.dead and q.position.distance_to(position) < r + q.r:
				q.shot()
				if kind == "fire":
					_explode()
					return
	else:
		if kind != "wave" and Minions.block(g, position, r, dmg):
			dead = true
			Fx.I.burst(position, 5, {"speed": [80.0, 360.0], "life": [0.15, 0.35], "size": [6.0, 12.0], "colors": [Color(0.7, 1.0, 0.9), Color(0.3, 0.9, 0.7)]})
			return
		var p := g.player
		if not p.dead and U.rect_circle(p.rect(), position, r) and p.hurt(dmg, position.x - vel.x * 0.02):
			if kind != "wave":
				dead = true
				var hc := [Color(1.0, 0.9, 0.6), Color(1.0, 0.45, 0.2)] if kind == "bullet" else [Color(0.85, 0.82, 0.7), Color(0.24, 0.86, 0.5)]
				Fx.I.burst(position, 5, {"speed": [80.0, 360.0], "life": [0.15, 0.35], "size": [6.0, 12.0], "colors": hc})

func _hit_enemy(e) -> void:
	if kind == "soul":
		SoulWisp.hit(self, e)
		return
	if kind == "fire":
		_explode()
		return
	var dir := U.sgn(vel.x)
	if dir == 0.0:
		dir = 1.0
	var res: String = e.hurt(dmg, {"from_x": position.x - dir * 48.0, "kb": 1.1 + power, "pierce": true, "stun": 0.3})
	Fx.I.burst(position, 8, {"speed": [120.0, 520.0], "life": [0.15, 0.4], "size": [6.0, 14.0], "colors": [Color.WHITE, Color(0.85, 0.7, 1.0), Color(0.55, 0.3, 1.0)]})
	Fx.I.pulse(position, 170.0, 0.15, Color(0.67, 0.39, 1.0), 1.2)
	Fx.I.x.crackle(position, 4, 70.0 + power * 70.0, 0.22, Color(0.78, 0.5, 1.0), 2.0)           # scariche che schizzano dal punto d'impatto
	Fx.I.x.ring(position, 80.0 + power * 60.0, 0.22, Color(0.85, 0.6, 1.7, 1.0))
	if res == "kill":
		Fx.I.freeze(0.04)
	if pierce <= 0:
		dead = true
	else:
		pierce -= 1

func _on_world() -> void:
	if kind == "fire":
		_explode()
		return
	var cols := [Color(0.85, 0.82, 0.7), Color(0.55, 0.52, 0.6)]
	if kind == "arcane":
		cols = [Color.WHITE, Color(0.85, 0.7, 1.0), Color(0.55, 0.3, 1.0)]
		Fx.I.pulse(position, 160.0 + power * 160.0, 0.2, Color(0.67, 0.39, 1.0), 1.2, true)
		Fx.I.x.crackle(position, 3 + int(power * 3.0), 60.0 + power * 80.0, 0.24, Color(0.78, 0.5, 1.0), 2.0)
		if power > 0.8:
			Fx.I.shake(8.0, 0.15)
	elif kind == "bullet":
		cols = [Color(1.0, 0.92, 0.65), Color(1.0, 0.55, 0.2)]
		if position.distance_to(g.player.mid()) < 1500.0:
			Sfx.play("ping", 0.5)
	elif kind != "arrow":
		cols = [Color(0.85, 1.0, 0.9), Color(0.24, 0.86, 0.5)]
	Fx.I.burst(position, int(5 + (power * 12.0 if kind == "arcane" else 0.0) + (4 if kind == "arcane" else 0)), {"speed": [80.0, 440.0], "life": [0.15, 0.4], "size": [4.0, 12.0], "colors": cols, "grav": 240.0, "add": kind != "arrow"})
	dead = true

func _expire() -> void:
	dead = true
	if kind == "fire":
		Fx.I.burst(position, 6, {"speed": [40.0, 200.0], "life": [0.2, 0.5], "size": [6.0, 14.0], "colors": [Color(1.0, 0.7, 0.2), Color(1.0, 0.42, 0.12)], "grav": -80.0})
	elif kind == "arcane":
		Fx.I.burst(position, 6, {"speed": [40.0, 200.0], "life": [0.2, 0.5], "size": [6.0, 12.0], "colors": [Color(0.85, 0.7, 1.0), Color(0.55, 0.3, 1.0)]})
	elif kind == "soul":
		Fx.I.burst(position, 8, {"speed": [30.0, 160.0], "life": [0.3, 0.7], "size": [6.0, 12.0], "colors": [Color(0.7, 1.0, 0.85), Color(0.25, 0.9, 0.5)], "grav": -120.0})

func shot() -> void:
	dead = true
	Fx.I.burst(position, 12, {"speed": [120.0, 440.0], "life": [0.2, 0.5], "size": [6.0, 16.0], "colors": [Color(0.85, 1.0, 0.9), Color(0.24, 0.86, 0.5), Color(0.11, 0.54, 0.32)]})
	Sfx.play("hit")

func _steer(dt: float) -> void:
	if t > 2.2:
		return
	var p := g.player
	var want := (p.mid() - position).angle()
	var cur := vel.angle()
	var diff := U.ang_diff(cur, want)
	var na := cur + clampf(diff, -1.5 * dt, 1.5 * dt)
	vel = Vector2.from_angle(na) * vel.length()

func _explode() -> void:
	dead = true
	var bf := g.has_boon("blackfire")
	var R := 128.0 * (1.35 if bf else 1.0)
	Sfx.play("boom")
	Fx.I.shake(10.0, 0.18)
	Fx.I.pulse(position, 330.0, 0.4, Color(0.6, 0.28, 0.08), 3.8)                                # lampo e luce (alone morbido: non deve coprire le fiamme)
	Fx.I.x.ring(position, R * 1.3, 0.32, Color(2.0, 1.1, 0.5, 1.0))                              # onda d'urto: arriva dove arriva il danno
	Fx.I.x.tongue_burst(position + Vector2(0.0, 8.0), 8, R * 1.6, 52.0, 0.55, 3, 2.6)            # palla di fuoco: lingue a ventaglio
	var fy := g.level.floor_below(position.x, position.y, 3)
	if fy > 0.0 and absf(fy - position.y) < 110.0 and not g.level.ground_at(floori(position.x / 64.0), floori(fy / 64.0) - 1):
		Fx.I.x.glow(Vector2(position.x, fy - 2.0), R * 1.25, 1.7, Color(1.0, 0.38, 0.08, 0.55), 0.26)          # il terreno resta rosso per un attimo
		Fx.I.burst(Vector2(position.x, fy - 4.0), 7, {"speed": [60.0, 260.0], "life": [0.4, 0.8], "size": [10.0, 22.0], "colors": [Color(0.5, 0.42, 0.36, 0.3)], "add": false, "ang": -PI * 0.5, "spread": 2.8, "grav": 60.0, "drag": 2.6, "end": 2.0})
	Fx.I.burst(position, 10, {"speed": [120.0, 520.0], "life": [0.25, 0.6], "size": [10.0, 24.0], "colors": [Color(1.0, 0.8, 0.4), Color(1.0, 0.55, 0.15), Color(1.0, 0.36, 0.1)], "drag": 3.0, "grav": -80.0, "energy": 1.1})
	Fx.I.burst(position, 14, {"speed": [80.0, 400.0], "life": [0.4, 0.9], "size": [4.0, 9.0], "colors": [Color(1.0, 0.7, 0.2), Color(1.0, 0.35, 0.1)], "grav": 520.0, "kind": 1, "coll": true})
	Fx.I.burst(position, 10, {"speed": [40.0, 220.0], "life": [0.9, 1.7], "size": [3.0, 6.0], "colors": [Color(1.0, 0.75, 0.3), Color(1.0, 0.45, 0.12)], "grav": -70.0, "drag": 1.3, "end": 0.3})   # braci che salgono piano
	Fx.I.burst(position, 8, {"speed": [40.0, 160.0], "life": [0.7, 1.4], "size": [24.0, 54.0], "colors": [Color(0.12, 0.09, 0.14, 0.55)], "add": false, "grav": -100.0, "drag": 1.5, "end": 1.8})
	for e in g.enemies:
		if e.dead or e.untargetable:
			continue
		var d: float = (e.mid() - position).length()
		var reach: float = R + e.b.w * 0.5
		if d > reach:
			continue
		var f := 1.0 - 0.55 * d / reach
		e.hurt(maxi(1, roundi(dmg * f)), {"from_x": position.x, "kb": 0.4 + 0.8 * f, "burn": 2.6 * (1.8 if bf else 1.0), "stun": 0.2})
	for br in g.barrels:
		if not br.dead and not br.lit and (br.center() - position).length() < R + 20.0:
			br.ignite()
	for q in g.projs:
		if not q.owner_p and q.shootable and not q.dead and q.position.distance_to(position) < R:
			q.shot()
	if owner_p:
		RunFx.brace(g, position)

func _trail(dt: float) -> void:
	if kind == "arrow" or kind == "bullet":
		return
	var rate := 80.0 if kind == "fire" else (120.0 if kind == "arcane" else 50.0)
	acc += dt * rate
	while acc >= 1.0:
		acc -= 1.0
		var bp := position - vel * 0.012 * randf_range(0.0, 2.0)
		if kind == "fire":
			Fx.I.add_l.spawn(bp + Vector2(randf_range(-6, 6), randf_range(-6, 6)), Vector2(-vel.x * 0.08 + randf_range(-48, 48), randf_range(-120, -20)), randf_range(0.2, 0.45), randf_range(14.0, 28.0), 4.0, Color(1.7, 0.9, 0.3, 0.9) if randf() < 0.5 else Color(1.6, 0.5, 0.15, 0.9), Color(1.0, 0.25, 0.05, 0.0), 0.0, 0.0, 0, false)
			if randf() < 0.18:
				Fx.I.mix_l.spawn(bp, Vector2(randf_range(-30, 30), randf_range(-70, -20)), randf_range(0.5, 0.9), 14.0, 40.0, Color(0.1, 0.08, 0.1, 0.45), Color(0.1, 0.08, 0.1, 0.0), 0.8, -40.0, 0, false)
			if randf() < 0.3:      # scintille che si staccano dalla palla e cadono
				Fx.I.add_l.spawn(bp, Vector2(randf_range(-70, 70), randf_range(-70, 30)), randf_range(0.45, 0.8), randf_range(3.0, 5.0), 1.0, Color(2.0, 1.2, 0.4, 1.0), Color(1.0, 0.3, 0.05, 0.0), 0.4, 420.0, 0, false)
		elif kind == "arcane":
			var s := r / 12.0
			Fx.I.add_l.spawn(bp + Vector2(randf_range(-8, 8), randf_range(-8, 8)) * s, Vector2(randf_range(-56, 56), randf_range(-56, 56)), randf_range(0.2, 0.5), randf_range(6.0, 8.0 + power * 12.0), 1.5, Color(1.0, 0.55, 2.0, 0.9) if randf() < 0.6 else Color(1.6, 1.2, 2.2, 0.9), Color(0.5, 0.2, 1.0, 0.0), 0.0, 0.0, 0, false)
		else:
			Fx.I.add_l.spawn(bp, Vector2(randf_range(-32, 32), randf_range(-80, -16)), randf_range(0.25, 0.5), randf_range(6.0, 14.0), 2.0, Color(0.3, 1.6, 0.8, 0.9), Color(0.1, 0.5, 0.3, 0.0), 0.0, 0.0, 0, false)

func _draw() -> void:
	var tex := U.glow_tex()
	var ang := vel.angle()
	var fl := 0.92 + 0.08 * sin(t * 31.0 + seed_v)
	match kind:
		"fire":
			draw_set_transform(Vector2.ZERO, ang - PI * 0.5, Vector2.ONE)     # la fiamma e' disegnata verso l'alto: la giro in modo che la punta stia dietro
			FlameArt.draw(self, Vector2.ZERO, r * 5.0 * clampf(vel.length() / 900.0, 0.6, 1.4), r * 2.2, t, seed_v, 0, 0.0, false)
			draw_set_transform(Vector2.ZERO, ang, Vector2(1.5, 1.0))
			draw_texture_rect(tex, Rect2(-r * 3.0, -r * 3.0, r * 6.0, r * 6.0), false, Color(1.0, 0.4, 0.08, 0.34 * fl))
			draw_texture_rect(tex, Rect2(-r * 1.7, -r * 1.7, r * 3.4, r * 3.4), false, Color(1.8, 0.95, 0.3, 0.95))
			draw_texture_rect(tex, Rect2(-r * 0.8, -r * 0.8, r * 1.6, r * 1.6), false, Color(3.0, 2.8, 2.2, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"arcane":
			var rr := r * fl
			draw_set_transform(Vector2.ZERO, ang, Vector2(2.2, 1.0))           # coda di cometa: un alone allungato dietro l'energia
			draw_texture_rect(tex, Rect2(-rr * 2.2, -rr * 1.3, rr * 2.6, rr * 2.6), false, Color(0.55, 0.22, 1.1, 0.5))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_texture_rect(tex, Rect2(-rr * 3.0, -rr * 3.0, rr * 6.0, rr * 6.0), false, Color(0.5, 0.2, 1.0, 0.45))
			draw_texture_rect(tex, Rect2(-rr * 1.6, -rr * 1.6, rr * 3.2, rr * 3.2), false, Color(1.2, 0.6, 2.2, 0.95))
			draw_texture_rect(tex, Rect2(-rr * 0.8, -rr * 0.8, rr * 1.6, rr * 1.6), false, Color(2.8, 2.5, 3.0, 1.0))
			for i in 3:
				var a0 := t * (6.0 + i * 3.0) * (1.0 if i % 2 == 0 else -1.0) + i * 2.1 + seed_v
				draw_arc(Vector2.ZERO, rr * (1.15 + i * 0.22), a0, a0 + 1.5, 14, Color(1.6, 1.0, 2.6, 0.9), 2.0 + power * 2.0)
			var rng := RandomNumberGenerator.new()
			rng.seed = int(t * 40.0) + int(seed_v * 10.0)
			for i in 2:
				var pts := PackedVector2Array([Vector2.ZERO])
				var d := Vector2.from_angle(rng.randf() * TAU)
				for k in 4:
					pts.append(pts[k] + d * rr * 0.55 + Vector2(rng.randf_range(-6, 6), rng.randf_range(-6, 6)))
				draw_polyline(pts, Color(2.0, 1.6, 2.8, 0.8), 1.5)
		"soul":
			SoulWisp.draw(self)
		"skull":
			draw_texture_rect(tex, Rect2(-r * 2.6, -r * 2.6, r * 5.2, r * 5.2), false, Color(0.2, 1.0, 0.5, 0.5))
			draw_texture_rect(tex, Rect2(-r * 1.2, -r * 1.2, r * 2.4, r * 2.4), false, Color(0.8, 2.0, 1.2, 0.9))
			draw_circle(Vector2.ZERO, r * 0.8, Color(0.82, 0.95, 0.85, 0.95))
			draw_circle(Vector2(-r * 0.3, -r * 0.1), r * 0.22, Color(0.02, 0.2, 0.1))
			draw_circle(Vector2(r * 0.3, -r * 0.1), r * 0.22, Color(0.02, 0.2, 0.1))
		"wave":
			draw_set_transform(Vector2(0, r * 0.4), 0.0, Vector2(0.8, 1.7))
			draw_texture_rect(tex, Rect2(-r * 2.4, -r * 2.4, r * 4.8, r * 4.8), false, Color(0.2, 1.2, 0.6, 0.8 * fl))
			draw_texture_rect(tex, Rect2(-r * 1.2, -r * 1.2, r * 2.4, r * 2.4), false, Color(1.2, 2.4, 1.6, 0.9))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"bullet":
			# pallottola tracciante: scia che sfuma verso la coda, punta incandescente
			var dir := vel.normalized()
			draw_polyline_colors(PackedVector2Array([-dir * 110.0, Vector2.ZERO]), PackedColorArray([Color(1.0, 0.4, 0.1, 0.0), Color(1.0, 0.55, 0.2, 0.45)]), 7.0)
			draw_polyline_colors(PackedVector2Array([-dir * 80.0, Vector2.ZERO]), PackedColorArray([Color(1.0, 0.6, 0.2, 0.0), Color(2.2, 1.8, 1.2, 1.0)]), 2.6)
			draw_texture_rect(tex, Rect2(-15.0, -15.0, 30.0, 30.0), false, Color(1.0, 0.55, 0.2, 0.55))
			draw_texture_rect(tex, Rect2(-6.0, -6.0, 12.0, 12.0), false, Color(2.6, 2.4, 2.0, 1.0))
		"arrow":
			draw_set_transform(Vector2.ZERO, ang, Vector2.ONE)
			draw_line(Vector2(-34, 0), Vector2(12, 0), Color(0.6, 0.5, 0.38), 3.0)
			draw_colored_polygon(PackedVector2Array([Vector2(12, -5), Vector2(26, 0), Vector2(12, 5)]), Color(0.62, 0.62, 0.7))
			draw_colored_polygon(PackedVector2Array([Vector2(-34, 0), Vector2(-26, -6), Vector2(-22, 0)]), Color(0.7, 0.68, 0.6))
			draw_colored_polygon(PackedVector2Array([Vector2(-34, 0), Vector2(-26, 6), Vector2(-22, 0)]), Color(0.7, 0.68, 0.6))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_:
			BossProj.draw(self)
