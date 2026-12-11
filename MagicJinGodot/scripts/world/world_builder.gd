class_name WorldBuilder
extends RefCounted
# Popola il mondo con nemici, oggetti, altari, portale e cancellate a partire dai dati del livello.

static func populate(g: Game) -> void:
	var d := g.level.data
	for sp in d.spawns:
		var e := g.spawn_enemy(sp[0], sp[1], sp[2], sp[3])
		if sp.size() > 4 and String(sp[4]) != "":
			Elite.make(g, e, String(sp[4]))
	for pk in d.pickups:
		var pos := Vector2(pk[1] * 64 + 32, d.surface_y(pk[2]) - 44.0)
		var p := Pickup.new()
		g.world.add_child(p)
		p.setup(g, pk[0], pos, true)
		g.pickups.append(p)
	for c in d.checkpoints:
		var cp := Checkpoint.new()
		g.world.add_child(cp)
		cp.setup(g, Vector2(c[0] * 64 + 32, d.surface_y(c[1])))
		g.checkpoints.append(cp)
	for rl in d.relics:
		var rp := Pickup.new()
		g.world.add_child(rp)
		rp.setup(g, "relic", Vector2(rl[0] * 64 + 32, d.surface_y(rl[1]) - 52.0), true)
		g.pickups.append(rp)
	for br in d.barrels:
		var bn := Barrel.new()
		g.world.add_child(bn)
		bn.setup(g, Vector2(br[0] * 64 + 32, d.surface_y(br[1])))
		g.barrels.append(bn)
	for ep in d.epitaphs:
		var en := Epitaph.new()
		g.world.add_child(en)
		en.setup(g, Vector2(ep[0] * 64 + 32, d.surface_y(ep[1])), ep[2])
		g.epitaphs.append(en)
	Traps.populate(g)
	if g.fauna != null:
		g.fauna.reset()
	g.level.reset_secrets()
	g.level.secret_nodes.clear()
	for i in d.secret_walls.size():
		var sw := SecretWall.new()
		g.world.add_child(sw)
		var e: Array = d.secret_walls[i]
		sw.setup(Rect2(float(e[0]) * 64.0, float(d.h - int(e[3])) * 64.0, float(int(e[1]) - int(e[0]) + 1) * 64.0, float(int(e[3]) - int(e[2])) * 64.0))
		g.level.secret_nodes.append(sw)
	g.portal = Portal.new()
	g.world.add_child(g.portal)
	g.portal.setup(g, d.portal_pos)
	if d.portal_open:
		g.portal.open_now()
	for r in d.gates:
		var gt := Gate.new()
		g.world.add_child(gt)
		gt.setup(g, r)
		g.gates.append(gt)
	g.gate = g.gates[0] if not g.gates.is_empty() else null
	g.debris = Debris.new()
	g.world.add_child(g.debris)
	g.debris.level = g.level
	RunObjects.populate(g)

static func clear(g: Game) -> void:
	for e in g.enemies:
		e.queue_free()
	g.enemies.clear()
	for p in g.pickups:
		p.queue_free()
	g.pickups.clear()
	for c in g.checkpoints:
		c.queue_free()
	g.checkpoints.clear()
	Minions.clear(g)
	Traps.clear(g)
	RunObjects.clear(g)
	if g.familiar != null and is_instance_valid(g.familiar):
		g.familiar.queue_free()
	g.familiar = null
	g.guardian = null
	for p in g.projs:
		p.queue_free()
	g.projs.clear()
	for n in g.barrels + g.epitaphs + g.level.secret_nodes + g.gates:
		if n != null and is_instance_valid(n):
			n.queue_free()
	g.barrels.clear()
	g.epitaphs.clear()
	g.gates.clear()
	g.level.secret_nodes.clear()
	g.level.closed_gates.clear()
	g.lore_text = ""
	g.lore_a = 0.0
	for n in [g.portal, g.debris]:
		if n != null:
			n.queue_free()
	g.portal = null
	g.gate = null
	g.debris = null
	g.boss = null
	g.boss_state = 0
