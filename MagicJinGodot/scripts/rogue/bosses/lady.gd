class_name Lady
extends BossBase
# La Dama Pallida: fluttua, svanisce e ricompare; corone di globi, un raggio che spazza la sala, picchiate, pioggia di
# lacrime e spettri. Quando il velo si strappa: cala il buio, compaiono le eco e lancia un urlo che va schivato.

const HOVER := 190.0
const SCREAM_R := 520.0

var look: LadyView
var aim := Vector2.ZERO
var hit_done := false
var pain := 0                  # danni presi di recente: quando sono troppi, svanisce

func setup(game: Game, feet: Vector2) -> void:
	kind = "lady"
	boss_init(game, feet, 72.0, 176.0, 140.0)
	b.y = feet.y - 70.0
	position = Vector2(b.x, b.y)
	title = "LA DAMA PALLIDA"
	subtitle = "Cent'anni di attesa finiscono stanotte."
	bar_col = Color(0.45, 0.68, 1.0)
	rise = 1.6
	rise_max = 1.6
	look = LadyView.new()
	look.e = self
	look.alpha = 0.0
	add_child(look)
	fire_light.color = Color(0.6, 0.75, 1.0)
	fire_light.texture_scale = 5.0
	go("drift", 0.0)
	Sfx.play("ghost", 1.0, 0.6)

func ceil_y() -> float:
	return float(g.level.data.arena.get("ceil", floor_y() - 800.0))

func hurt(dmg: int, o: Dictionary = {}) -> String:
	var r := super.hurt(dmg, o)
	if r == "hit" and not o.has("dot"):
		pain += dmg
		if pain > max_hp / 7 and (state == "drift" or state == "recover"):
			_vanish()
	return r

func tick(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt)
	if rise > 0.0:
		rise -= dt
		look.alpha = 1.0 - clampf(rise / rise_max, 0.0, 1.0)
		_wisps(dt * 3.0)
		look.tick_view(dt)
		return
	tick_burn(dt)
	if dead:
		return
	fire_light.energy = maxf(fire_light.energy, 0.75)
	if enter_phase(2, 0.55, "Il velo si strappa!"):
		_tear_veil()
	state_t -= dt
	atk_cd -= dt
	if g.args.has("noai"):
		b.vx = 0.0
		b.vy = 0.0
	else:
		_think(dt)
	b.x = clamp_x(b.x + b.vx * dt, 50.0)
	b.y = clampf(b.y + b.vy * dt, ceil_y() + b.h + 8.0, floor_y() - 4.0)
	position = Vector2(b.x, b.y)
	if state != "vanish" and state != "appear":
		look.alpha = 1.0
		contact(1)
	_wisps(dt)
	look.tick_view(dt)

func _wisps(dt: float) -> void:
	if randf() < dt * 12.0:
		Fx.I.add_l.spawn(Vector2(b.x + randf_range(-50.0, 50.0), b.y - randf_range(0.0, 60.0)), Vector2(randf_range(-20.0, 20.0), randf_range(20.0, 90.0)), randf_range(0.6, 1.1), randf_range(5.0, 11.0), 1.0, Color(0.7, 0.9, 1.5, 0.6), Color(0.3, 0.4, 1.0, 0.0), 0.8, 20.0, 0, false)

func _fly(pt: Vector2, speed: float, dt: float) -> void:
	var d := pt - Vector2(b.x, b.y)
	var want := d.normalized() * minf(speed, d.length() * 2.6)
	b.vx = U.damp(b.vx, want.x, 3.4, dt)
	b.vy = U.damp(b.vy, want.y, 3.4, dt)

func _brake(dt: float) -> void:
	b.vx = U.damp(b.vx, 0.0, 6.0, dt)
	b.vy = U.damp(b.vy, sin(t * 2.2) * 22.0, 4.0, dt)

func _think(dt: float) -> void:
	var p := g.player
	var dx := p.b.x - b.x
	var fast := phase >= 2
	var busy := state == "swoop" or state == "beam"
	if absf(dx) > 20.0 and not busy:
		face = 1 if dx > 0.0 else -1
	match state:
		"drift":
			var side := -1.0 if dx > 0.0 else 1.0
			_fly(Vector2(clamp_x(p.b.x + side * 330.0, 80.0), floor_y() - HOVER + 60.0 + sin(t * 1.7) * 70.0), 330.0 if fast else 240.0, dt)
			if atk_cd <= 0.0 and not p.dead:
				_next()
		"orbs_wind":
			_brake(dt)
			if state_t <= 0.0:
				_orbs()
				_rest(0.55)
		"beam_wind":
			_brake(dt)
			if state_t <= 0.0:
				_beams()
				go("beam", 2.2)
		"beam":
			b.vx = 0.0
			b.vy = 0.0
			if state_t <= 0.0:
				_rest(0.45)
		"swoop_wind":
			_fly(Vector2(b.x - face * 100.0, floor_y() - HOVER - 70.0), 210.0, dt)
			if state_t <= 0.0:
				aim = (p.mid() - mid()).normalized()
				hit_done = false
				go("swoop", 0.62)
				Sfx.play("ghost", 0.9, 1.35)
		"swoop":
			b.vx = aim.x * 880.0
			b.vy = aim.y * 880.0
			if not hit_done and not p.dead and rect().intersects(p.rect()) and p.hurt(1, b.x):
				hit_done = true
			if state_t <= 0.0:
				_rest(0.75)
		"rain_wind":
			_fly(Vector2(b.x, floor_y() - HOVER - 160.0), 240.0, dt)
			if state_t <= 0.0:
				_rain()
				_rest(0.6)
		"summon_wind":
			_brake(dt)
			if state_t <= 0.0:
				_call_ghosts()
				_rest(0.45)
		"scream_wind":
			_brake(dt)
			if state_t <= 0.0:
				go("scream", 0.55)
				_scream_start()
		"scream":
			_brake(dt)
			_scream()
			if state_t <= 0.0:
				_rest(0.85)
		"roar":
			_brake(dt)
			if state_t <= 0.0:
				_echoes()
				go("drift", 0.0)
		"vanish":
			_brake(dt)
			look.alpha = clampf(state_t / state_max, 0.0, 1.0)
			if state_t <= 0.0:
				_teleport()
				go("appear", 0.35)
		"appear":
			_brake(dt)
			look.alpha = 1.0 - clampf(state_t / state_max, 0.0, 1.0)
			if state_t <= 0.0:
				invuln = false
				untargetable = false
				go("drift", 0.0)
				atk_cd = minf(atk_cd, 0.2)
		_:
			_brake(dt)
			if state_t <= 0.0:
				go("drift", 0.0)

func _next() -> void:
	var fast := phase >= 2
	var cycle: Array = ["orbs", "swoop", "beam", "vanish", "rain", "summon", "swoop"]
	if fast:
		cycle = ["beam", "orbs", "scream", "vanish", "rain", "swoop", "echo", "swoop"]
	var a: String = cycle[pattern % cycle.size()]
	pattern += 1
	if a == "summon" and summoned_alive() >= 2:
		a = "orbs"
	if a == "echo" and summoned_alive() >= 2:
		a = "rain"
	match a:
		"orbs":
			go("orbs_wind", 0.6 if fast else 0.85)
			Sfx.play("ghost", 0.8, 0.9)
		"beam":
			go("beam_wind", 0.3)
		"swoop":
			go("swoop_wind", 0.5 if fast else 0.65)
		"rain":
			go("rain_wind", 0.7)
		"summon":
			go("summon_wind", 0.9)
			Sfx.play("summon")
		"scream":
			go("scream_wind", 0.95)
			Sfx.play("ghost", 1.0, 0.55)
		"echo":
			go("roar", 0.7)
		_:
			_vanish()

func _rest(tm: float) -> void:
	var fast := phase >= 2
	atk_cd = (randf_range(0.4, 0.8) if fast else randf_range(0.8, 1.3)) * Settings.pace_mul()
	go("recover", tm * (0.8 if fast else 1.0))

func _vanish() -> void:
	pain = 0
	invuln = true
	untargetable = true
	go("vanish", 0.35)
	Sfx.play("whisper", 0.8, 0.8)

func _teleport() -> void:
	var p := g.player
	var x := b.x
	for i in 8:
		x = randf_range(arena_x0() + 120.0, arena_x1() - 120.0)
		var d := absf(x - p.b.x)
		if d > 320.0 and d < 780.0:
			break
	Fx.I.burst(mid(), 22, {"speed": [60.0, 320.0], "life": [0.4, 0.8], "size": [8.0, 18.0], "colors": [Color(0.7, 0.85, 1.6), Color.WHITE], "grav": -120.0, "drag": 1.6})
	b.x = x
	b.y = floor_y() - randf_range(70.0, 200.0)
	b.vx = 0.0
	b.vy = 0.0
	position = Vector2(b.x, b.y)
	reset_physics_interpolation()
	Fx.I.pulse(mid(), 320.0, 0.4, Color(0.55, 0.7, 1.0), 1.5, true)

func _orbs() -> void:
	var c := position + Vector2(0.0, -120.0)
	var n := 12 if phase >= 2 else 8
	var base := randf() * TAU
	for i in n:
		var a := base + TAU * float(i) / float(n)
		BossProj.shoot(g, "orb", c + Vector2.from_angle(a) * 44.0, Vector2.from_angle(a) * 250.0)
	Sfx.play("summon", 0.8, 1.45)
	Fx.I.pulse(c, 320.0, 0.35, Color(0.55, 0.7, 1.0), 1.4, true)

# un raggio che passa sulla strega; con il velo strappato sono due che si incrociano
func _beams() -> void:
	var from := Vector2(0.0, -134.0)
	var a := (g.player.mid() - (position + from)).angle()
	var s := 1.0 if randf() < 0.5 else -1.0
	Beam.spawn(g, self, from, a - s * 0.55, s * 0.9, 0.9, 1.2)
	if phase >= 2:
		Beam.spawn(g, self, from, a + s * 0.85, -s * 0.9, 0.9, 1.2)
	Sfx.play("ghost", 0.8, 0.75)

func _rain() -> void:
	var p := g.player
	var n := 10 if phase >= 2 else 7
	for i in n:
		var x := clamp_x(p.b.x + (float(i) - float(n - 1) * 0.5) * 135.0 + randf_range(-40.0, 40.0), 30.0)
		BossProj.shoot(g, "tear", Vector2(x, ceil_y() + 40.0 + randf_range(0.0, 70.0)), Vector2(0.0, randf_range(10.0, 110.0)))
	Sfx.play("whisper", 0.9, 1.5)

func _call_ghosts() -> void:
	for i in 2:
		if summoned_alive() >= 3:
			break
		var s := -1.0 if i == 0 else 1.0
		summon("ghost", Vector2(clamp_x(b.x + s * 270.0, 80.0), floor_y() - 40.0))
	Sfx.play("summon")

func _echoes() -> void:
	for i in 2:
		if summoned_alive() >= 3:
			break
		var s := -1.0 if i == 0 else 1.0
		summon("echo", Vector2(clamp_x(b.x + s * 380.0, 100.0), floor_y()), 0.7)
	Sfx.play("ghost", 0.8, 1.2)

func _tear_veil() -> void:
	invuln = false
	untargetable = false
	look.alpha = 1.0
	look.torn = true
	g.ambient_target = Color(0.065, 0.065, 0.13)      # cala il buio nella sala
	go("roar", 1.3)

func _scream_start() -> void:
	hit_done = false
	Sfx.play("roar", 1.0, 1.65)
	Sfx.play("ghost", 1.0, 0.5)
	Fx.I.shake(24.0, 0.55)
	Fx.I.flash(Color(0.7, 0.8, 1.0), 0.25)
	Fx.I.x.ring(mid(), SCREAM_R, 0.55, Color(1.1, 1.4, 2.6, 1.0))
	Fx.I.x.ring(mid(), SCREAM_R * 0.7, 0.45, Color(0.7, 0.9, 1.8, 0.8))
	for q in g.projs:                                  # l'urlo disfa anche le magie in volo
		if q.owner_p and not q.dead and q.position.distance_to(mid()) < SCREAM_R * 0.8:
			q.dead = true

func _scream() -> void:
	var p := g.player
	if hit_done or p.dead:
		return
	var u := 1.0 - clampf(state_t / state_max, 0.0, 1.0)
	var d := p.mid().distance_to(mid())
	if absf(d - SCREAM_R * u) < 62.0 or (u < 0.2 and d < 130.0):
		hit_done = p.hurt(1, b.x)

func die(o: Dictionary = {}) -> void:
	g.zone_idx = -1                                    # la luce della sala torna quella di prima
	Fx.I.burst(mid(), 60, {"speed": [80.0, 620.0], "life": [0.6, 1.6], "size": [8.0, 24.0], "colors": [Color(0.75, 0.9, 1.7), Color.WHITE, Color(0.4, 0.5, 1.4)], "grav": -160.0, "drag": 1.4})
	Sfx.play("ghost", 1.0, 0.45)
	look.visible = false
	super.die(o)
