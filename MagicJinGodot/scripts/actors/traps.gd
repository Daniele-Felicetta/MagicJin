class_name Traps
extends RefCounted
# Le trappole del livello: getti di fiamma, pendoli e punte che cadono. I dati stanno in LevelData.

static func populate(g: Game) -> void:
	var d := g.level.data
	for v in d.vents:
		var n := FlameVent.new()
		g.world.add_child(n)
		n.setup(g, Vector2(float(v[0]) * 64.0 + 32.0, d.surface_y(int(v[1]))), float(v[2]))
		g.traps.append(n)
	for pd in d.pendulums:
		var n := PendulumTrap.new()
		g.world.add_child(n)
		n.setup(g, Vector2(float(pd[0]) * 64.0 + 32.0, d.surface_y(int(pd[1]))), float(pd[2]), float(pd[3]))
		g.traps.append(n)
	for sp in d.falling:
		var n := FallingSpike.new()
		g.world.add_child(n)
		n.setup(g, Vector2(float(sp[0]) * 64.0 + 32.0, d.surface_y(int(sp[1]))))
		g.traps.append(n)

static func tick_all(g: Game, dt: float) -> void:
	var keep: Array = []
	for n in g.traps:
		n.tick(dt)
		if n.dead:
			n.queue_free()
		else:
			keep.append(n)
	g.traps = keep

static func clear(g: Game) -> void:
	for n in g.traps:
		if is_instance_valid(n):
			n.queue_free()
	g.traps.clear()
