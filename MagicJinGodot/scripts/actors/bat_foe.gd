class_name BatFoe
extends Enemy
# Pipistrello delle tombe: volteggia sopra la strega, stride e si tuffa. Fragile, ma in gruppo non perdona.

const SIGHT := 700.0

var home := Vector2.ZERO
var atk_cd := 1.0
var dive := Vector2.ZERO
var side := 1.0
var hit_done := false
var hit_m := false
var art: BatArt

func setup(game: Game, feet: Vector2) -> void:
	kind = "bat"
	init_enemy(game, feet, 46.0, 34.0)
	b.y = feet.y - 96.0
	home = Vector2(b.x, b.y)
	position = home
	hp = maxi(1, roundi(3.0 * Settings.enemy_hp_mul()))
	max_hp = hp
	score_v = 90
	loot_mana = 0.35
	loot_hp = 0.05
	bones = false
	kb_mul = 1.3
	side = 1.0 if randf() < 0.5 else -1.0
	atk_cd = randf_range(0.9, 2.2) * Settings.pace_mul()
	fire_light.texture_scale = 1.4
	go("idle", 0.0)
	art = BatArt.new()
	art.e = self
	add_child(art)

func hurt(dmg: int, o: Dictionary = {}) -> String:
	var r := super.hurt(dmg, o)
	if r == "hit" and not o.has("dot") and state == "windup":
		go("recover", 0.4)
		atk_cd = 0.9
	return r

func death_fx(_o: Dictionary, m: Vector2) -> void:
	Sfx.play("bat", 0.7, 0.65)
	Fx.I.burst(m, 16, {"speed": [80.0, 380.0], "life": [0.4, 0.9], "size": [6.0, 14.0], "colors": [Color(0.24, 0.1, 0.3, 0.9), Color(0.45, 0.2, 0.5, 0.8)], "add": false, "grav": 500.0, "drag": 1.8, "end": 0.5})
	Fx.I.burst(m, 5, {"speed": [80.0, 300.0], "life": [0.3, 0.6], "size": [3.0, 6.0], "colors": [Color(0.9, 0.86, 0.74)], "add": false, "grav": 900.0, "coll": true})
	Fx.I.pulse(m, 150.0, 0.3, Color(0.8, 0.35, 0.9), 0.8)

func tick(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt)
	bar_t = maxf(0.0, bar_t - dt)
	if rise > 0.0:                               # evocato: si condensa dal buio
		rise -= dt
		art.modulate.a = 1.0 - clampf(rise / rise_max, 0.0, 1.0)
		art.tick_view(dt)
		return
	art.modulate.a = 1.0
	tick_burn(dt)
	if dead:
		return
	if stun > 0.0:
		stun -= dt
		b.vx = U.approach(b.vx, 0.0, 900.0 * dt)
		b.vy = U.approach(b.vy, 0.0, 900.0 * dt)
	else:
		_think(dt)
	_fly(dt)
	position = Vector2(b.x, b.y)
	if b.y > g.level.world_h + 200.0:
		dead = true
	art.tick_view(dt)

# vola senza attraversare muri e pavimenti
func _fly(dt: float) -> void:
	var nx := b.x + b.vx * dt
	if g.level.solid_px(nx + U.sgn(b.vx) * 23.0, b.y - 17.0):
		b.vx *= -0.4
	else:
		b.x = nx
	var ny := b.y + b.vy * dt
	if g.level.solid_px(b.x, ny if b.vy > 0.0 else ny - 34.0):
		b.vy *= -0.4
	else:
		b.y = ny

func _steer(pt: Vector2, speed: float, lam: float, dt: float) -> void:
	var d := pt - mid()
	var want := d.normalized() * minf(speed, d.length() * 3.0)
	b.vx = U.damp(b.vx, want.x, lam, dt)
	b.vy = U.damp(b.vy, want.y, lam, dt)

func _think(dt: float) -> void:
	if g.args.has("noai"):
		b.vx = 0.0
		b.vy = 0.0
		return
	var p := g.player
	var to := p.mid() - mid()
	var dist := to.length()
	atk_cd -= dt
	state_t -= dt
	match state:
		"idle":
			_steer(home + Vector2(sin(t * 1.7) * 50.0, sin(t * 2.9) * 22.0 - 17.0), 120.0, 3.0, dt)
			if not p.dead and dist < SIGHT and not g.level.ray(b.x, b.y - 17.0, p.b.x, p.mid().y):
				go("chase", 0.0)
				Sfx.play("bat", 0.55, 1.1)
		"chase":
			if absf(to.x) > 12.0:
				face = 1 if to.x > 0.0 else -1
			if randf() < dt * 0.5:
				side = -side
			_steer(p.mid() + Vector2(-side * 200.0 + sin(t * 3.1) * 40.0, -150.0 + sin(t * 4.3) * 30.0), 300.0, 3.5, dt)
			if p.dead or dist > SIGHT * 1.8:
				home = Vector2(b.x, b.y)
				go("idle", 0.0)
			elif atk_cd <= 0.0 and dist < 480.0:
				go("windup", 0.42)
				Sfx.play("bat", 0.8, 1.4)
		"windup":
			_steer(mid() + Vector2(0.0, -30.0), 60.0, 6.0, dt)
			if state_t <= 0.0:
				dive = (p.mid() - mid()).normalized()
				go("dive", 0.5)
				hit_done = false
				hit_m = false
		"dive":
			b.vx = dive.x * 660.0
			b.vy = dive.y * 660.0
			if not hit_done and not p.dead and rect().intersects(p.rect()) and p.hurt(1, b.x):
				hit_done = true
			if not hit_m and Minions.strike(g, rect(), b.x):
				hit_m = true
			if state_t <= 0.0:
				atk_cd = randf_range(1.6, 2.8) * Settings.pace_mul()
				go("recover", 0.7)
		_:
			_steer(p.mid() + Vector2(-side * 260.0, -230.0), 260.0, 3.0, dt)
			if state_t <= 0.0:
				go("chase", 0.0)
