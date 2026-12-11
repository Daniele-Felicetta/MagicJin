class_name Elite
extends Node2D
# Nemici d'elite: un affisso li rende piu' pericolosi (e piu' generosi). Questo nodo ne disegna l'aura e il comportamento.

const COLORS := {"ardente": Color(1.0, 0.5, 0.15), "corazzato": Color(0.7, 0.8, 1.0),
	"frenetico": Color(1.0, 0.22, 0.32), "spettrale": Color(0.4, 1.0, 0.85)}

var g: Game
var e: Enemy
var affix := ""
var t := 0.0
var tp_t := 3.0

static func make(game: Game, enemy: Enemy, p_affix: String) -> void:
	var n := Elite.new()
	n.g = game
	n.e = enemy
	n.affix = p_affix
	enemy.elite = p_affix
	enemy.score_v *= 3
	enemy.loot_mana = 1.0
	enemy.loot_hp = maxf(enemy.loot_hp, 0.3)
	var hp_k := 1.5
	match p_affix:
		"ardente":
			enemy.burn_mul = 0.0
		"corazzato":
			hp_k = 2.3
			enemy.kb_mul *= 0.35
			enemy.stun_mul *= 0.4
		"frenetico":
			enemy.time_mul = 1.4
			hp_k = 1.35
	enemy.max_hp = roundi(enemy.max_hp * hp_k)
	enemy.hp = enemy.max_hp
	n.material = U.add_mat()
	n.show_behind_parent = true
	var l := PointLight2D.new()
	l.texture = U.light_tex()
	l.color = COLORS[p_affix]
	l.energy = 0.8
	l.texture_scale = 2.2
	l.height = 110.0
	l.position = Vector2(0.0, -enemy.b.h * 0.5)
	n.add_child(l)
	enemy.add_child(n)
	enemy.elite_fx = n

func tick(dt: float) -> void:
	t += dt
	var m := e.mid()
	var c: Color = COLORS[affix]
	if randf() < dt * 14.0:
		Fx.I.add_l.spawn(m + Vector2(randf_range(-26, 26), randf_range(-40, 30)), Vector2(randf_range(-20, 20), randf_range(-110, -40)), randf_range(0.4, 0.8), randf_range(4.0, 8.0), 1.0, Color(c.r * 1.8, c.g * 1.8, c.b * 1.8, 0.85), Color(c.r, c.g, c.b, 0.0), 0.0, 0.0, 0, false)
	if affix == "spettrale" and e.rise <= 0.0 and e.state != "dormant" and e.freeze_t <= 0.0:
		tp_t -= dt
		if tp_t <= 0.0:
			tp_t = randf_range(3.2, 5.0)
			_blink()
	Redraw.req(self)

# lo spettrale compare alle spalle della strega
func _blink() -> void:
	var p := g.player
	var dist := absf(p.b.x - e.b.x)
	if p.dead or dist < 190.0 or dist > 800.0:
		return
	var x := p.b.x - float(p.face) * 150.0
	var d := g.level.data
	var tx := floori(x / 64.0)
	var s := floori((p.b.y + 2.0) / 64.0)
	if not LevelCheck.standing(d, tx, s):
		return
	var old := e.mid()
	Fx.I.burst(old, 16, {"speed": [60.0, 240.0], "life": [0.3, 0.6], "size": [8.0, 16.0], "colors": [Color(0.5, 1.4, 1.1)]})
	e.b.x = x
	e.b.y = s * 64.0
	e.b.vx = 0.0
	e.b.vy = 0.0
	e.position = Vector2(e.b.x, e.b.y)
	e.reset_physics_interpolation()
	e.face = 1 if p.b.x > x else -1
	Fx.I.pulse(e.mid(), 220.0, 0.3, Color(0.4, 1.0, 0.85), 1.4, true)
	Sfx.play("whisper", 0.5, 1.4)

# l'ardente muore in una fiammata
func on_death() -> void:
	if affix != "ardente":
		return
	var m := e.mid()
	Sfx.play("boom", 0.8)
	Fx.I.pulse(m, 300.0, 0.4, Color(1.0, 0.45, 0.12), 2.0, true)
	var fy := g.level.floor_below(e.b.x, e.b.y - 20.0, 4)
	if fy > 0.0:
		FirePool.spawn(g, Vector2(e.b.x, fy), 3.2, 66.0, false)

func _draw() -> void:
	var c: Color = COLORS[affix]
	var h := e.b.h
	var k := 0.85 + 0.15 * sin(t * 6.0)
	draw_texture_rect(U.glow_tex(), Rect2(-60.0, -h - 10.0, 120.0, h + 20.0), false, Color(c.r, c.g, c.b, 0.3 * k))
	# corona sospesa
	var top := Vector2(0.0, -h - 26.0 + sin(t * 3.0) * 3.0)
	var gold := Color(c.r * 2.0, c.g * 2.0, c.b * 2.0, 0.95)
	draw_polyline(PackedVector2Array([top + Vector2(-13, 6), top + Vector2(-13, -6), top + Vector2(-6, 0), top + Vector2(0, -10), top + Vector2(6, 0), top + Vector2(13, -6), top + Vector2(13, 6), top + Vector2(-13, 6)]), gold, 2.4)
