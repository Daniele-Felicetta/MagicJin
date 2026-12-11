class_name Spells
extends RefCounted
# Definizione dei lanci: ogni magia crea un proiettile e gli effetti di partenza.

static func cast_fire(g: Game, w: Witch, d: Vector2) -> void:
	var h := w.hand()
	var p := Proj.new()
	p.setup(g, "fire", true, h, d * 940.0, 16.0, 3, 1.5)
	g.add_proj(p)
	Fx.I.burst(h, 10, {"ang": d.angle(), "spread": 0.9, "speed": [120.0, 440.0], "life": [0.15, 0.35], "size": [8.0, 20.0], "colors": [Color(1.0, 0.95, 0.7), Color(1.0, 0.7, 0.2), Color(1.0, 0.42, 0.12)]})
	Fx.I.pulse(h, 210.0, 0.15, Color(1.0, 0.55, 0.16), 1.3)
	Sfx.play("fire")

static func cast_arcane(g: Game, w: Witch, d: Vector2, power: float) -> void:
	var h := w.hand()
	var big := power >= 0.85
	var r := 12.0 + power * 24.0
	var sp := 1680.0 + power * 240.0
	var pierce := 2
	if big:
		pierce = 9999
	elif power > 0.45:
		pierce = 4
	var p := Proj.new()
	p.setup(g, "arcane", true, h, d * sp, r, 4 + roundi(power * 8.0), 0.9, {"power": power, "pierce": pierce})
	g.add_proj(p)
	if g.run != null and g.run.has("prisma"):          # reliquia: due raggi laterali piu' sottili
		for side in [-0.24, 0.24]:
			var q := Proj.new()
			q.setup(g, "arcane", true, h, d.rotated(side) * sp, r * 0.7, 2 + roundi(power * 5.0), 0.8, {"power": power * 0.6, "pierce": 1})
			g.add_proj(q)
	Fx.I.burst(h, 8 + roundi(power * 14.0), {"ang": d.angle(), "spread": 1.2, "speed": [120.0, 560.0], "life": [0.15, 0.4], "size": [6.0, 14.0 + power * 12.0], "colors": [Color.WHITE, Color(0.85, 0.7, 1.0), Color(0.55, 0.3, 1.0)]})
	Fx.I.pulse(h, 220.0 + power * 160.0, 0.2, Color(0.63, 0.35, 1.0), 1.5, true)
	if big:
		Fx.I.shake(10.0, 0.2)
	Sfx.play("arcane_big" if big else "arcane")

# Anime erranti: tre fuochi fatui partono larghi e poi si lanciano sui tre nemici piu' vicini (anche dietro i muri)
static func cast_soul(g: Game, w: Witch, d: Vector2) -> void:
	var h := w.hand()
	var tl := SoulWisp.targets(g, h, SoulWisp.RANGE)
	var offs := [-1.0, -0.3, 0.45]
	if g.has_boon("wisps"):
		offs = [-1.25, -0.7, -0.15, 0.4, 0.95]
	if g.run != null and g.run.has("gemello"):
		offs = offs + [-1.6, 1.45]
	for i in offs.size():
		var p := Proj.new()
		p.setup(g, "soul", true, h, Vector2.from_angle(d.angle() + float(offs[i])) * 420.0, 15.0, 2, 2.8)
		if not tl.is_empty():
			p.target = tl[i % tl.size()][1]
		g.add_proj(p)
	Fx.I.burst(h, 14, {"ang": d.angle(), "spread": 1.3, "speed": [100.0, 460.0], "life": [0.2, 0.5], "size": [6.0, 14.0], "colors": [Color(0.85, 1.0, 0.9), Color(0.3, 1.0, 0.6), Color(0.1, 0.7, 0.4)]})
	Fx.I.pulse(h, 230.0, 0.2, Color(0.3, 1.0, 0.6), 1.3, true)
	Sfx.play("soul")
