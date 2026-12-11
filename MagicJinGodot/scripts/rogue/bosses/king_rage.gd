class_name KingRage
extends RefCounted
# Terza fase del Re delle Ossa (in fondo alla discesa): file di punte che gli corrono davanti e pioggia di teschi.

var boss: Boss
var on := false
var cd := 1.8
var rain_cd := 3.5

func _init(b: Boss) -> void:
	boss = b

func start() -> void:
	on = true
	for i in 10:                               # la sala trema: punte in tutta l'arena a ondate
		var x := lerpf(boss.arena_x0() + 90.0, boss.arena_x1() - 90.0, float(i) / 9.0)
		Eruption.spawn(boss.g, Vector2(x, boss.floor_y()), 0.7 + 0.5 * float(i % 2), 130.0)

func tick(dt: float) -> void:
	if not on or boss.state == "stunned":
		return
	var g := boss.g
	cd -= dt
	rain_cd -= dt
	if cd <= 0.0:
		cd = 3.4
		var dir := U.sgn(g.player.b.x - boss.b.x)
		if dir == 0.0:
			dir = float(boss.face)
		for i in 9:
			var x := boss.b.x + dir * (150.0 + float(i) * 125.0)
			if x < boss.arena_x0() + 40.0 or x > boss.arena_x1() - 40.0:
				break
			Eruption.spawn(g, Vector2(x, boss.floor_y()), 0.1 * float(i), 140.0)
	if rain_cd <= 0.0:
		rain_cd = 5.6
		var top := float(g.level.data.arena.get("ceil", boss.floor_y() - 640.0)) + 28.0
		for i in 7:
			var x := boss.clamp_x(g.player.b.x + randf_range(-560.0, 560.0), 40.0)
			BossProj.shoot(g, "drop", Vector2(x, top - float(i) * 6.0), Vector2(0.0, randf_range(0.0, 140.0)))
		Sfx.play("summon")
		Fx.I.shake(10.0, 0.4)
