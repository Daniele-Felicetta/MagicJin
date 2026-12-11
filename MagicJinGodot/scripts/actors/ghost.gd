class_name Ghost
extends Enemy
# Spettro piangente: fluttua attraverso i muri, urla e si lancia sulla strega. Il fuoco lo attraversa:
# lo feriscono solo l'energia viola, le anime erranti e i servi d'ombra.

const SIGHT := 820.0
const HOVER := 150.0

var home := Vector2.ZERO
var atk_cd := 1.0
var lunge_dir := Vector2.RIGHT
var hit_done := false
var hit_m := false
var gv: GhostView

func setup(game: Game, feet: Vector2) -> void:
	kind = "ghost"
	init_enemy(game, feet, 44.0, 96.0)
	b.y = feet.y - HOVER
	home = Vector2(b.x, b.y)
	position = Vector2(b.x, b.y)
	hp = maxi(1, roundi(7.0 * Settings.enemy_hp_mul()))
	max_hp = hp
	score_v = 300
	loot_mana = 0.9
	loot_hp = 0.3
	bones = false
	ethereal = true
	kb_mul = 0.35
	burn_mul = 0.0
	face = -1
	atk_cd = randf_range(0.6, 1.6)
	fire_light.color = Color(0.4, 1.0, 0.85)
	fire_light.energy = 0.7
	fire_light.texture_scale = 3.0
	go("idle", 0.0)
	gv = GhostView.new()
	gv.e = self
	add_child(gv)

# il fuoco non lo tocca: servono energia viola (pierce), anime erranti (pierce) o servi e corvo (spirit)
func hurt(dmg: int, o: Dictionary = {}) -> String:
	if dead or rise > 0.0:
		return "ignored"
	if not (o.has("pierce") or o.has("spirit")):
		flash_shield = 0.1
		Fx.I.burst(mid(), 3, {"speed": [40.0, 160.0], "life": [0.15, 0.3], "size": [4.0, 8.0], "colors": [Color(0.5, 1.0, 0.9), Color.WHITE]})
		return "block"
	var was := state
	var r := super.hurt(dmg, o)
	if r == "hit" and was == "windup":
		go("recover", 0.7)
		atk_cd = 1.2
	return r

func die(_o: Dictionary = {}) -> void:
	dead = true
	g.kills += 1
	g.add_kill(score_v)
	var m := mid()
	Sfx.play("ghost", 0.6, 1.5)
	Fx.I.shake(5.0, 0.12)
	Fx.I.burst(m, 30, {"speed": [60.0, 380.0], "life": [0.5, 1.1], "size": [8.0, 20.0], "colors": [Color(0.5, 1.0, 0.9), Color(0.3, 0.8, 1.0), Color.WHITE], "grav": -200.0, "drag": 1.4})
	Fx.I.pulse(m, 300.0, 0.5, Color(0.4, 1.0, 0.85), 1.3, true)
	g.drop(m, randf() < loot_mana, randf() < loot_hp)
	if g.has_boon("thirst"):
		g.player.add_mana(12.0)
	fire_light.energy = 0.0
	if elite_fx != null:
		elite_fx.on_death()
	if g.run != null:
		g.director.on_kill(self)

func tick(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt)
	flash_shield = maxf(0.0, flash_shield - dt)
	bar_t = maxf(0.0, bar_t - dt)
	if rise > 0.0:                               # evocato: si condensa dalla nebbia
		rise -= dt
		gv.modulate.a = 1.0 - clampf(rise / rise_max, 0.0, 1.0)
		gv.tick_view(dt)
		return
	gv.modulate.a = 1.0
	if stun > 0.0:
		stun -= dt
		b.vx = U.approach(b.vx, 0.0, 1400.0 * dt)
		b.vy = U.approach(b.vy, 0.0, 1400.0 * dt)
	else:
		think(dt)
	b.x += b.vx * dt
	b.y += b.vy * dt
	position = Vector2(b.x, b.y)
	if b.y > g.level.world_h + 200.0:
		dead = true
	fire_light.energy = 0.7 + 0.15 * sin(t * 7.0) + (0.5 if state == "windup" else 0.0)
	gv.tick_view(dt)

func _fly_to(pt: Vector2, speed: float, dt: float) -> void:
	var d := pt - mid()
	var want := d.normalized() * minf(speed, d.length() * 3.0)
	b.vx = U.damp(b.vx, want.x, 4.0, dt)
	b.vy = U.damp(b.vy, want.y, 4.0, dt)

func think(dt: float) -> void:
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
			_fly_to(home + Vector2(sin(t * 0.8) * 60.0, sin(t * 1.3) * 18.0 - b.h * 0.5), 90.0, dt)
			if not p.dead and dist < SIGHT:
				go("chase", 0.0)
				Sfx.play("ghost", 0.35, 1.1)
		"chase":
			if absf(to.x) > 20.0:
				face = 1 if to.x > 0.0 else -1
			_fly_to(p.mid() + Vector2(-U.sgn(to.x) * 240.0, -40.0), 175.0, dt)
			if p.dead or dist > SIGHT * 1.7:
				go("idle", 0.0)
			elif atk_cd <= 0.0 and dist < 460.0:
				go("windup", 0.8)
				Sfx.play("ghost", 0.7)
		"windup":
			b.vx = U.damp(b.vx, 0.0, 8.0, dt)
			b.vy = U.damp(b.vy, 0.0, 8.0, dt)
			face = 1 if to.x > 0.0 else -1
			aim_ang = to.angle()
			if state_t <= 0.0:
				lunge_dir = to.normalized()
				go("lunge", 0.5)
				hit_done = false
				hit_m = false
		"lunge":
			b.vx = lunge_dir.x * 780.0
			b.vy = lunge_dir.y * 780.0
			if not hit_done and not p.dead and rect().intersects(p.rect()) and p.hurt(1, b.x):
				hit_done = true
			if not hit_m and Minions.strike(g, rect(), b.x):
				hit_m = true
			if state_t <= 0.0:
				atk_cd = randf_range(1.8, 2.8) * Settings.pace_mul()
				go("recover", 1.0)
		"recover":
			b.vx = U.damp(b.vx, 0.0, 3.0, dt)
			b.vy = U.damp(b.vy, 0.0, 3.0, dt)
			if state_t <= 0.0:
				go("chase", 0.0)
