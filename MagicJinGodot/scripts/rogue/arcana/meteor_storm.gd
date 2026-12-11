class_name MeteorStorm
extends Node2D
# Arcano: una pioggia di meteore di fuoco cade sui nemici vicini (o davanti alla strega).

const DUR := 1.7

var g: Game
var t := 0.0
var dead := false
var n := 10
var shot := 0
var targets: Array = []
var center := Vector2.ZERO

static func cast(game: Game, w: Witch) -> void:
	var m := MeteorStorm.new()
	m.g = game
	m.n = 8 + 2 * Arcana.level(game)
	m.center = w.mid() + Vector2(float(w.face) * 280.0, 0.0)
	for e in game.enemies:
		if not e.dead and not e.untargetable and e.state != "dormant" and (e.mid() - w.mid()).length() < 800.0:
			m.targets.append(e)
	game.world.add_child(m)
	game.traps.append(m)
	Sfx.play("thunder", 0.35, 1.3)
	Fx.I.flash(Color(1.0, 0.5, 0.2), 0.25)

func tick(dt: float) -> void:
	t += dt
	while shot < n and t >= float(shot) * DUR / float(n):
		_drop()
		shot += 1
	if t > DUR:
		dead = true

func _drop() -> void:
	var aim := center + Vector2(randf_range(-380.0, 380.0), 0.0)
	if not targets.is_empty():
		var e = targets[shot % targets.size()]
		if is_instance_valid(e) and not e.dead:
			aim = e.mid() + Vector2(randf_range(-30.0, 30.0), 0.0)
	var from := aim + Vector2(randf_range(-160.0, 160.0), -40.0)
	var k := 0
	while k < 28 and not g.level.solid_px(from.x, from.y - 24.0):      # fino al soffitto o a 700 px
		from.y -= 24.0
		k += 1
	var v := (aim - from).normalized() * 1150.0
	if v.y < 200.0:
		v = Vector2(v.x * 0.3, 1100.0)
	var p := Proj.new()
	p.setup(g, "fire", true, from, v, 19.0, Arcana.dmg(g, 4.0), 2.0)
	g.add_proj(p)
	Fx.I.pulse(from, 150.0, 0.2, Color(1.0, 0.55, 0.16), 1.2)
	Sfx.play("fire", 0.45, 0.7)
