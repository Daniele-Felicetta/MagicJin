class_name BossBase
extends Enemy
# Base dei boss: nome sulla barra, fasi, limiti dell'arena, evocazioni e morte spettacolare.

var title := "BOSS"
var subtitle := ""
var phase := 1
var atk_cd := 1.4
var pattern := 0
var invuln := false            # intoccabile (sepolto, in teletrasporto, ruggito di fase)
var bar_col := Color(1.0, 0.2, 0.2)

func boss_init(game: Game, feet: Vector2, w: float, h: float, base_hp: float) -> void:
	init_enemy(game, feet, w, h)
	hp = roundi(base_hp * Settings.enemy_hp_mul())
	max_hp = hp
	score_v = 5000
	kb_mul = 0.1
	stun_mul = 0.15
	burn_mul = 0.5
	loot_mana = 0.0
	loot_hp = 0.0
	bones = false
	face = -1

func hurt(dmg: int, o: Dictionary = {}) -> String:
	if invuln:
		if not o.has("dot"):
			Fx.I.burst(mid(), 4, {"speed": [60.0, 240.0], "life": [0.15, 0.3], "size": [4.0, 9.0], "colors": [Color(0.8, 0.8, 1.0)]})
		return "blocked"
	return super.hurt(dmg, o)

# ---------- arena ----------
func arena_x0() -> float:
	return float(g.level.data.arena.get("x0", b.x - 900.0))

func arena_x1() -> float:
	return float(g.level.data.arena.get("x1", b.x + 900.0))

func floor_y() -> float:
	return float(g.level.data.arena.get("floor", b.y))

func clamp_x(x: float, margin: float = 80.0) -> float:
	return clampf(x, arena_x0() + margin, arena_x1() - margin)

# passa alla fase indicata quando la vita scende sotto la frazione data; true la prima volta
func enter_phase(n: int, frac: float, line: String) -> bool:
	if phase >= n or float(hp) > float(max_hp) * frac:
		return false
	phase = n
	Sfx.play("roar")
	Fx.I.shake(28.0, 0.9)
	Fx.I.flash(Color(1.0, 0.23, 0.23), 0.4)
	if line != "":
		g.banner(line, 2.2)
	return true

# ---------- servi ----------
func summoned_alive() -> int:
	var c := 0
	for e in g.enemies:
		if e.summoned and not e.dead:
			c += 1
	return c

func summon(kind: String, feet: Vector2, rise_t: float = 0.9) -> Enemy:
	var e := g.spawn_enemy_at(kind, feet, false)
	e.rise = rise_t
	e.rise_max = maxf(rise_t, 0.001)
	e.summoned = true
	e.loot_mana = 0.3
	e.loot_hp = 0.1
	Fx.I.pulse(feet, 240.0, 0.6, Color(0.24, 0.86, 0.5), 1.0)
	return e

# colpisce la strega se il corpo del boss la tocca
func contact(dmg: int) -> void:
	var p := g.player
	if not p.dead and b.rect().intersects(p.rect()):
		p.hurt(dmg, b.x)

func die(_o: Dictionary = {}) -> void:
	dead = true
	g.kills += 1
	g.score += score_v
	g.slow_t = 1.6
	Fx.I.freeze(0.25)
	Fx.I.shake(36.0, 1.5)
	Fx.I.flash(Color.WHITE, 0.9)
	Sfx.play("die")
	Sfx.play("roar")
	var m := mid()
	g.debris.skeleton_burst(m, 0.0, true)
	Fx.I.burst(m, 90, {"speed": [160.0, 1040.0], "life": [0.6, 1.8], "size": [8.0, 26.0], "colors": [Color(0.49, 1.0, 0.6), Color(0.85, 1.0, 0.9), Color(0.72, 0.42, 1.0), Color.WHITE], "drag": 1.2, "grav": -80.0})
	Fx.I.pulse(m, 900.0, 1.4, Color(0.47, 1.0, 0.67), 2.4, true)
	g.drop(m + Vector2(-96, 0), true, true)
	g.drop(m + Vector2(96, 0), true, true)
	if fire_light != null:
		fire_light.energy = 0.0
	if g.run != null:
		g.director.on_boss_down(self)
