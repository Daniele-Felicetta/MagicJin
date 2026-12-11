class_name Enemy
extends Node2D
# Base dei nemici scheletrici: vita, danno, ustioni, stordimento, morte e bottino.

var g: Game
var b: Body
var face := -1
var hp := 8
var max_hp := 8
var dead := false
var untargetable := false
var flash := 0.0
var flash_shield := 0.0
var stun := 0.0
var burn_t := 0.0
var burn_tick := 0.0
var bar_t := 0.0
var score_v := 100
var rise := 0.0
var rise_max := 1.0
var t := randf() * 10.0
var loot_mana := 0.6
var loot_hp := 0.12
var kb_mul := 1.0
var stun_mul := 1.0
var burn_mul := 1.0
var summoned := false
var bones := true              # lascia dei resti che la strega puo' risvegliare
var ethereal := false          # incorporeo: le fiammate lo attraversano senza esplodere
var state := "idle"
var state_t := 0.0
var state_max := 1.0
var chase_speed := 248.0
var aim_ang := 0.0
var view: SkelView
var fire_light: PointLight2D
var kind := "warrior"
var time_mul := 1.0            # elite frenetici: tutto accelerato
var freeze_t := 0.0            # congelato (arcano Gelo)
var elite := ""                # affisso d'elite (discesa)
var elite_fx: Elite

func mid() -> Vector2:
	return b.center()

func rect() -> Rect2:
	return b.rect()

func go(s: String, tm: float) -> void:
	state = s
	state_t = tm
	state_max = maxf(tm, 0.0001)

func pose_state() -> String:
	return state

func state_prog() -> float:
	if state_max <= 0.0001:
		return 0.0
	return clampf(1.0 - state_t / state_max, 0.0, 1.0)

func init_enemy(game: Game, feet: Vector2, w: float, h: float) -> void:
	g = game
	b = Body.new(w, h)
	b.x = feet.x
	b.y = feet.y
	position = feet
	z_index = Cfg.Z_ENEMY
	fire_light = PointLight2D.new()
	fire_light.texture = U.light_tex()
	fire_light.color = Color(1.0, 0.5, 0.18)
	fire_light.height = 120.0
	fire_light.texture_scale = 2.2
	fire_light.energy = 0.0
	fire_light.position = Vector2(0, -b.h * 0.5)
	add_child(fire_light)

# o: from_x, kb, stun, burn, pierce, dot
func hurt(dmg: int, o: Dictionary = {}) -> String:
	if dead or rise > 0.0:
		return "ignored"
	if g.run != null and not o.has("dot"):
		dmg = RunFx.damage(g, self, dmg, o)
	hp -= dmg
	flash = 0.1
	bar_t = 2.2
	var m := mid()
	if o.has("dot"):
		Fx.I.burst(m + Vector2(randf_range(-12, 12), randf_range(-20, 20)), 3, {"speed": [40.0, 160.0], "life": [0.2, 0.4], "size": [5.0, 10.0], "colors": [Color(1.0, 0.65, 0.2), Color(1.0, 0.4, 0.1)], "grav": -200.0})
	else:
		var fx_from: float = o.get("from_x", m.x)
		var dir := U.sgn(m.x - fx_from)
		if dir == 0.0:
			dir = 1.0
		var kb: float = float(o.get("kb", 1.0)) * kb_mul
		if kb > 0.0:
			b.vx = dir * 340.0 * kb
			if kb > 0.4:
				b.vy = minf(b.vy, -200.0 * kb)
		stun = maxf(stun, float(o.get("stun", 0.15)) * stun_mul)
		Sfx.play("hit")
		Fx.I.burst(m, 6, {"speed": [80.0, 360.0], "life": [0.2, 0.45], "size": [3.0, 7.0], "colors": [Color(0.93, 0.9, 0.8), Color(0.71, 0.67, 0.57)], "add": false, "grav": 880.0, "coll": true, "end": 0.6})
		Fx.I.burst(m, 4, {"speed": [60.0, 260.0], "life": [0.12, 0.25], "size": [5.0, 12.0], "colors": [Color(1.0, 0.95, 0.8)]})
	if o.has("burn"):
		burn_t = maxf(burn_t, float(o["burn"]) * burn_mul)
	if hp <= 0:
		die(o)
		return "kill"
	return "hit"

func tick_burn(dt: float) -> void:
	if burn_t <= 0.0:
		fire_light.energy = move_toward(fire_light.energy, 0.0, dt * 4.0)
		return
	burn_t -= dt
	burn_tick -= dt
	fire_light.energy = 1.0 + 0.3 * sin(t * 25.0)
	if burn_tick <= 0.0:
		burn_tick = 0.5
		hurt(1, {"dot": true})
		if dead:
			return
		if g.has_boon("blackfire"):
			Boons.spread_burn(g, self)
	if randf() < dt * 40.0:
		Fx.I.add_l.spawn(Vector2(b.x + randf_range(-16, 16), b.y - randf_range(8, b.h)), Vector2(randf_range(-30, 30), randf_range(-180, -60)), randf_range(0.25, 0.5), randf_range(8.0, 18.0), 2.0, Color(1.8, 0.95, 0.3, 0.9) if randf() < 0.5 else Color(1.6, 0.45, 0.12, 0.9), Color(1.0, 0.2, 0.05, 0.0), 0.0, 0.0, 0, false)

func die(o: Dictionary = {}) -> void:
	var was_burning := burn_t > 0.0
	dead = true
	g.kills += 1
	g.add_kill(score_v)
	var m := mid()
	death_fx(o, m)
	if bones and not summoned and kind != "king":
		g.add_remains(Vector2(b.x, b.y))
	g.drop(m, randf() < loot_mana, randf() < loot_hp)
	if g.has_boon("thirst"):
		g.player.add_mana(12.0)
	if was_burning and g.has_boon("pyre"):
		Boons.pyre(g, m)
	fire_light.energy = 0.0
	if elite_fx != null:
		elite_fx.on_death()
	if g.run != null:
		g.director.on_kill(self)

# la morte che si vede: ossa che volano e anima che sale (chi non e' uno scheletro la cambia)
func death_fx(o: Dictionary, m: Vector2) -> void:
	Sfx.play("rattle")
	Fx.I.shake(6.0, 0.12)
	var push := U.sgn(m.x - float(o.get("from_x", m.x))) * 160.0
	g.debris.skeleton_burst(m, push, kind == "king")
	Fx.I.burst(m, 12, {"speed": [60.0, 340.0], "life": [0.4, 0.9], "size": [8.0, 18.0], "colors": [Color(0.49, 1.0, 0.6), Color(0.72, 0.42, 1.0)], "grav": -160.0, "drag": 1.2})
	Fx.I.burst(m + Vector2(0.0, 14.0), 7, {"speed": [30.0, 170.0], "life": [0.5, 1.0], "size": [14.0, 30.0], "colors": [Color(0.62, 0.58, 0.52, 0.3)], "add": false, "grav": -15.0, "drag": 2.2, "end": 2.2})     # polvere d'ossa
	Fx.I.add_l.spawn(m, Vector2(randf_range(-20.0, 20.0), randf_range(-70.0, -40.0)), 1.4, 26.0, 8.0, Color(0.5, 1.4, 0.8, 0.5), Color(0.4, 0.8, 1.2, 0.0), 0.6, -30.0, 0, false)      # l'anima sale piano
	Fx.I.pulse(m, 220.0, 0.4, Color(0.4, 1.0, 0.6), 0.9)
