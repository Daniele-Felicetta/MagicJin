class_name Wyrm
extends BossBase
# La Serpe d'Ossa: una testa e una coda di vertebre che la segue. Serpeggia nell'aria, si avventa (e se sbatte resta
# stordita), si inabissa ed emerge sotto la strega, sputa schegge e fa piovere teschi. Ferita, perde pezzi di coda
# che scoppiano in corone di schegge.

const SEGS := 14
const SPACING := 40.0
const FREE := ["dive", "under", "warn", "leap"]      # stati in cui puo' scendere sotto il pavimento

var segs: Array = []
var trail: Array = []          # posizioni passate della testa: la piu' recente in fondo
var vel := Vector2(0.0, -200.0)
var way := Vector2.ZERO
var heading := -PI / 2.0
var aim := Vector2.RIGHT
var spawn_x := 0.0
var fwd_cd := 0.0              # i colpi sulla coda non si sommano nello stesso istante
var look: WyrmArt

func setup(game: Game, feet: Vector2) -> void:
	kind = "wyrm"
	boss_init(game, feet, 84.0, 72.0, 165.0)
	spawn_x = b.x
	b.y = floor_y() + 160.0
	position = Vector2(b.x, b.y)
	title = "LA SERPE D'OSSA"
	subtitle = "Dentro di lei c'è ancora posto."
	bar_col = Color(0.92, 0.68, 0.3)
	rise = 1.8
	rise_max = 1.8
	go("weave", 0.0)
	for i in range(SEGS - 1, -1, -1):                # prima la punta della coda: la vicina alla testa sta sopra
		var s := WyrmSeg.new()
		g.world.add_child(s)
		s.setup(g, self, i, b.center())
		g.enemies.append(s)
		segs.push_front(s)
	look = WyrmArt.new()
	look.e = self
	add_child(look)
	fire_light.color = Color(1.0, 0.7, 0.3)
	Sfx.play("roar", 1.0, 0.65)
	Sfx.play("rattle", 1.0, 0.5)
	Fx.I.shake(24.0, 1.4)

func ceil_y() -> float:
	return float(g.level.data.arena.get("ceil", floor_y() - 800.0))

func hurt(dmg: int, o: Dictionary = {}) -> String:
	if state == "stunned":
		dmg = ceili(dmg * 1.5)
	return super.hurt(dmg, o)

func tick(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt)
	fwd_cd = maxf(0.0, fwd_cd - dt)
	if rise > 0.0:                                    # emerge dal pavimento avvolgendosi
		rise -= dt
		var k := 1.0 - clampf(rise / rise_max, 0.0, 1.0)
		var c := Vector2(spawn_x + sin(k * TAU) * 130.0, lerpf(floor_y() + 160.0, floor_y() - 340.0, U.smooth(0.0, 1.0, k)))
		vel = (c - b.center()) / maxf(dt, 0.001)
		heading = vel.angle()
		_place(c)
		_rumble(dt * 2.0, spawn_x)
		_follow()
		look.tick_view(dt)
		return
	tick_burn(dt)
	if dead:
		return
	if enter_phase(2, 0.55, "La Serpe si spezza!"):
		_shed(5)
		go("roar", 1.1)
	state_t -= dt
	atk_cd -= dt
	if g.args.has("noai"):
		vel = Vector2.ZERO
	else:
		_think(dt)
	_move(dt)
	var below := b.center().y > floor_y() - 8.0
	invuln = below
	untargetable = below
	_follow()
	if not below:
		contact(2 if state == "charge" or state == "leap" else 1)
	look.tick_view(dt)

func _place(c: Vector2) -> void:
	b.x = c.x
	b.y = c.y + b.h * 0.5
	position = Vector2(b.x, b.y)

func _steer(to: Vector2, speed: float, turn: float, dt: float) -> void:
	var cur := vel.angle() if vel.length() > 10.0 else heading
	var a := cur + clampf(U.ang_diff(cur, (to - b.center()).angle()), -turn * dt, turn * dt)
	vel = Vector2.from_angle(a) * U.damp(vel.length(), speed, 3.0, dt)

func _think(dt: float) -> void:
	var p := g.player
	var c := b.center()
	var fast := phase >= 2
	match state:
		"weave":
			if way == Vector2.ZERO or c.distance_to(way) < 120.0:
				_new_way()
			_steer(way, 400.0 if fast else 310.0, 2.9, dt)
			if atk_cd <= 0.0 and not p.dead:
				_next()
		"spit_wind":
			_steer(p.mid(), 90.0, 3.6, dt)
			if state_t <= 0.0:
				_spit()
				_rest()
		"charge_wind":
			_steer(p.mid(), 45.0, 6.0, dt)
			if state_t > 0.22:                        # poi la mira resta ferma: si puo' scansare
				aim = (p.mid() - c).normalized()
			if state_t <= 0.0:
				go("charge", 1.1)
				vel = aim * (1100.0 if fast else 940.0)
				Sfx.play("roar", 0.8, 1.25)
		"charge":
			if state_t <= 0.0:
				_rest()
		"stunned":
			vel = vel.lerp(Vector2(0.0, 170.0), 1.0 - exp(-4.0 * dt))
			if state_t <= 0.0:
				_rest()
		"dive":
			_steer(Vector2(c.x + vel.x * 0.25, floor_y() + 500.0), 640.0, 4.5, dt)
			if c.y > floor_y() + 150.0:
				go("under", 0.8 if fast else 1.15)
		"under":
			var tx := clamp_x(p.b.x, 90.0)
			vel = Vector2(clampf((tx - c.x) * 4.0, -720.0, 720.0), (floor_y() + 170.0 - c.y) * 4.0)
			_rumble(dt, c.x)
			if state_t <= 0.0:
				Eruption.spawn(g, Vector2(c.x, floor_y()), 0.0, 200.0)
				go("warn", Eruption.WARN)
		"warn":
			vel = Vector2.ZERO
			_rumble(dt * 2.5, c.x)
			if state_t <= 0.0:
				_leap()
		"leap":
			vel.y += 1350.0 * dt
			if vel.y > 150.0 and c.y > floor_y() - 270.0:
				_rest()
		"rain_wind":
			_steer(Vector2(clamp_x(p.b.x, 220.0), ceil_y() + 150.0), 320.0, 3.2, dt)
			if state_t <= 0.0:
				_rain()
				_rest()
		_:
			vel = vel.lerp(Vector2.ZERO, 1.0 - exp(-5.0 * dt))
			if state_t <= 0.0:
				_rest()

func _move(dt: float) -> void:
	var n := b.center() + vel * dt
	if state == "weave":
		n += vel.orthogonal().normalized() * sin(t * 5.4) * 120.0 * dt
	var x := clampf(n.x, arena_x0() + 48.0, arena_x1() - 48.0)
	var y := n.y if FREE.has(state) else clampf(n.y, ceil_y() + 48.0, floor_y() - 42.0)
	var hit := absf(x - n.x) > 0.5 or absf(y - n.y) > 0.5
	_place(Vector2(x, y))
	if vel.length() > 40.0:
		heading = vel.angle()
	if state == "charge" and hit:
		_crash()

# la coda ripercorre la strada fatta dalla testa, una vertebra ogni SPACING pixel
func _follow() -> void:
	var c := b.center()
	if trail.is_empty() or (trail[-1] as Vector2).distance_to(c) >= 4.0:
		trail.append(c)
		if trail.size() > 240:
			trail.pop_front()
	var from := c
	var ahead := c
	var done := 0.0
	var j := trail.size() - 1
	for k in segs.size():
		var want := 50.0 + SPACING * float(k)
		while j >= 0:
			var q: Vector2 = trail[j]
			var d := from.distance_to(q)
			if done + d >= want:
				from = from.move_toward(q, want - done)
				done = want
				break
			done += d
			from = q
			j -= 1
		(segs[k] as WyrmSeg).place(from, ahead)
		ahead = from

func _new_way() -> void:
	var mid_x := (arena_x0() + arena_x1()) * 0.5
	var x := randf_range(mid_x + 160.0, arena_x1() - 130.0) if b.x < mid_x else randf_range(arena_x0() + 130.0, mid_x - 160.0)
	way = Vector2(x, randf_range(ceil_y() + 120.0, floor_y() - 120.0))

func _next() -> void:
	var fast := phase >= 2
	var cycle: Array = ["spit", "charge", "dive", "spit", "rain", "charge"]
	if fast:
		cycle = ["charge", "dive", "spit", "rain", "dive", "charge", "shed", "spit"]
	var a: String = cycle[pattern % cycle.size()]
	pattern += 1
	if a == "shed" and segs.size() <= 6:
		a = "charge"
	match a:
		"spit":
			go("spit_wind", 0.45 if fast else 0.65)
		"charge":
			go("charge_wind", 0.65 if fast else 0.85)
			Sfx.play("aim", 0.8, 0.7)
		"dive":
			go("dive", 0.0)
			Sfx.play("scrape", 0.8, 0.6)
		"rain":
			go("rain_wind", 0.95)
			Sfx.play("roar", 0.6, 0.8)
		_:
			_shed(2)
			_rest()

func _rest() -> void:
	var fast := phase >= 2
	atk_cd = (randf_range(0.7, 1.3) if fast else randf_range(1.4, 2.2)) * Settings.pace_mul()
	way = Vector2.ZERO
	go("weave", 0.0)

func _crash() -> void:
	var c := b.center()
	vel = Vector2(-vel.x * 0.12, -40.0)
	go("stunned", 1.6)
	Sfx.play("slam")
	Sfx.play("rattle", 1.0, 0.7)
	Fx.I.shake(26.0, 0.5)
	Fx.I.pulse(c, 420.0, 0.4, Color(1.0, 0.75, 0.4), 1.5, true)
	Fx.I.burst(c + aim * 44.0, 24, {"speed": [120.0, 540.0], "life": [0.3, 0.9], "size": [6.0, 18.0], "colors": [Color(0.9, 0.86, 0.72), Color(0.5, 0.45, 0.4)], "add": false, "grav": 1200.0, "coll": true})

func _spit() -> void:
	var c := b.center()
	var base := (g.player.mid() - c).angle()
	var n := 7 if phase >= 2 else 5
	for i in n:
		var a := base + (float(i) - float(n - 1) * 0.5) * 0.2
		BossProj.shoot(g, "shard", c + Vector2.from_angle(base) * 52.0, Vector2.from_angle(a) * 540.0)
	Sfx.play("shot", 0.55, 0.55)
	Sfx.play("rattle", 0.8, 0.8)

func _rain() -> void:
	var n := 11 if phase >= 2 else 8
	for i in n:
		var x := clamp_x(g.player.b.x + (float(i) - float(n - 1) * 0.5) * 125.0 + randf_range(-45.0, 45.0), 30.0)
		BossProj.shoot(g, "drop", Vector2(x, ceil_y() + 30.0 + randf_range(0.0, 80.0)), Vector2(0.0, randf_range(0.0, 120.0)))
	Sfx.play("rockfall", 0.8)
	Fx.I.shake(10.0, 0.4)

func _leap() -> void:
	var c := Vector2(b.center().x, floor_y() + 110.0)
	_place(c)
	reset_physics_interpolation()
	var s := 1.0 if g.player.b.x > c.x else -1.0
	vel = Vector2(s * randf_range(170.0, 320.0), -1180.0)
	heading = vel.angle()
	go("leap", 0.0)
	Sfx.play("slam")
	Sfx.play("roar", 0.7, 0.8)
	Fx.I.shake(22.0, 0.45)
	var at := Vector2(c.x, floor_y())
	Fx.I.pulse(at + Vector2(0.0, -20.0), 420.0, 0.4, Color(1.0, 0.7, 0.35), 1.5, true)
	Fx.I.burst(at, 30, {"ang": -PI / 2.0, "spread": 2.2, "speed": [180.0, 760.0], "life": [0.35, 1.0], "size": [8.0, 22.0], "colors": [Color(0.55, 0.5, 0.42), Color(0.85, 0.8, 0.66)], "add": false, "grav": 1500.0, "coll": true})

func _rumble(dt: float, x: float) -> void:
	if randf() < dt * 34.0:
		Fx.I.burst(Vector2(x + randf_range(-60.0, 60.0), floor_y()), 1, {"ang": -PI / 2.0, "spread": 1.2, "speed": [90.0, 320.0], "life": [0.3, 0.7], "size": [6.0, 16.0], "colors": [Color(0.55, 0.5, 0.42, 0.85)], "add": false, "grav": 1000.0})

# stacca le ultime vertebre: cadono, ticchettano e scoppiano
func _shed(n: int) -> void:
	for i in n:
		if segs.size() <= 5:
			break
		var s: WyrmSeg = segs.pop_back()
		BoneMine.spawn(g, s.mid(), 1.1 + 0.3 * float(i))
		s.dead = true
	Sfx.play("rattle", 1.0, 0.6)

func die(o: Dictionary = {}) -> void:
	for i in segs.size():
		var s: WyrmSeg = segs[i]
		if not is_instance_valid(s) or s.dead:
			continue
		Fx.I.burst(s.mid(), 10, {"speed": [80.0, 460.0], "life": [0.4, 1.1], "size": [6.0, 16.0], "colors": [Color(0.9, 0.86, 0.72), Color(1.0, 0.75, 0.35)], "grav": 700.0, "coll": true})
		if i % 3 == 0:
			g.debris.skeleton_burst(s.mid(), 0.0, false)
		s.dead = true
	segs.clear()
	look.visible = false
	super.die(o)
