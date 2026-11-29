class_name Minions
extends RefCounted
# Il Risveglio: lancio dell'incantesimo, limiti e interazioni dei servi d'ombra con nemici e proiettili.

const RANGE := 460.0
const LIFE := 20.0

static var tip_done := false

static func cap(g: Game) -> int:
	return 2 + (2 if g.has_boon("legion") else 0)

static func life(g: Game) -> float:
	return LIFE + (8.0 if g.has_boon("legion") else 0.0)

static func nearest_remains(g: Game, w: Witch) -> Remains:
	var best: Remains = null
	var bd := RANGE
	var c := w.mid()
	for r in g.remains:
		if r.dead:
			continue
		var d: float = r.position.distance_to(c)
		if d < bd:
			bd = d
			best = r
	return best

# risveglia i resti piu' vicini; false se non ce ne sono (non costa anima)
static func cast(g: Game, w: Witch) -> bool:
	var r := nearest_remains(g, w)
	if r == null:
		return false
	r.dead = true
	var n := 2 if g.has_boon("legion") else 1
	for i in n:
		var feet := r.position + Vector2((float(i) - float(n - 1) * 0.5) * 60.0, 0.0)
		if g.level.solid_px(feet.x, feet.y - 30.0):
			feet = r.position
		spawn(g, feet)
	var c := r.position + Vector2(0.0, -20.0)
	Fx.I.pulse(c, 340.0, 0.5, Color(0.3, 1.0, 0.8), 1.5, true)
	Fx.I.burst(c, 26, {"ang": -PI / 2.0, "spread": 1.8, "speed": [100.0, 460.0], "life": [0.4, 0.9], "size": [6.0, 16.0], "colors": [Color(0.7, 1.0, 0.9), Color(0.3, 1.0, 0.75), Color(0.2, 0.7, 0.9)], "grav": -120.0, "drag": 1.2})
	Fx.I.shake(5.0, 0.2)
	return true

static func spawn(g: Game, feet: Vector2) -> void:
	while g.minions.size() >= cap(g):
		var old: Minion = g.minions.pop_front()
		if is_instance_valid(old):
			old.crumble(false)
			old.queue_free()
	var m := Minion.new()
	g.world.add_child(m)
	m.setup(g, feet, g.minions.size(), life(g))
	g.minions.append(m)
	if Settings.dev:
		print("[dev] servo risvegliato in x=%.0f (servi: %d)" % [feet.x, g.minions.size()])

# un nemico colpisce con una lama: ferisce il primo servo nel rettangolo
static func strike(g: Game, hb: Rect2, from_x: float, dmg: int = 1) -> bool:
	for m in g.minions:
		if not m.dead and m.rise <= 0.0 and hb.intersects(m.rect()):
			m.take(dmg, from_x)
			return true
	return false

# un proiettile nemico si schianta su un servo (fa da scudo contro frecce e pallottole)
static func block(g: Game, pos: Vector2, r: float, dmg: int) -> bool:
	for m in g.minions:
		if not m.dead and m.rise <= 0.0 and U.rect_circle(m.rect(), pos, r):
			m.take(dmg, pos.x)
			return true
	return false

# dono "servi esplosivi": quando un servo cade, scoppia
static func blast(g: Game, pos: Vector2) -> void:
	Sfx.play("boom", 0.7)
	Fx.I.pulse(pos, 300.0, 0.35, Color(0.3, 1.0, 0.8), 1.8, true)
	Fx.I.shake(7.0, 0.15)
	for e in g.enemies:
		if e.dead or e.untargetable or e.state == "dormant":
			continue
		if (e.mid() - pos).length() < 150.0 + e.b.w * 0.5:
			e.hurt(3, {"from_x": pos.x, "kb": 1.0, "stun": 0.3, "spirit": true})

# un passo di gioco: resti e servi
static func tick_all(g: Game, dt: float) -> void:
	var keep: Array = []
	for r in g.remains:
		r.tick(dt)
		if r.dead:
			r.queue_free()
		else:
			keep.append(r)
	g.remains = keep
	var alive: Array = []
	for m in g.minions:
		m.tick(dt)
		if m.dead:
			m.queue_free()
		else:
			alive.append(m)
	g.minions = alive

static func clear(g: Game) -> void:
	for n in g.remains + g.minions:
		if is_instance_valid(n):
			n.queue_free()
	g.remains.clear()
	g.minions.clear()
