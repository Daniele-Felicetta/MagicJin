class_name RogueBot
extends RefCounted
# Pilota di prova per la discesa: visita oggetti e altari seguendo il percorso di LevelCheck, combatte nelle sale
# sigillate e contro i boss, poi entra nel portale. Se resta fermo si sposta di un nodo (e lo conta: percorsi dubbi).

var g: Game
var key := ""
var path: Array = []
var goal := Vector2.ZERO
var goal_obj: Variant = null
var repath_t := 0.0
var node := Vector2i(-1, -1)
var still_t := 0.0
var best_rem := 99999
var trace_t := 0.0
var teleports := 0
var jump_t := 0.0
var fire_t := 0.0
var arc_t := 0.0
var arcano_t := 2.0
var log_t := 0.0
var over_t := 0.0
var done := {}               # oggetti e altari gia' visitati in questo livello
var boss_t := 0.0
var seen := {}               # stati attraversati dal boss (quante volte): quali attacchi si sono visti
var boss_last := ""
var cross_t := 0.0
var path_ms := 0.0            # il calcolo di percorso più lungo (per distinguere i picchi del pilota da quelli del gioco)

func _init(game: Game) -> void:
	g = game

func release() -> void:
	for a in ["left", "right", "jump", "down", "fire", "arcane", "arcano", "use", "dash"]:
		Input.action_release(a)

# vero = ha finito (discesa conclusa)
func tick(dt: float) -> bool:
	var p := g.player
	if g.state == "runover":
		over_t += dt
		release()
		return over_t > 1.5
	if g.state != "play":
		release()
		return false
	if g.args.has("god"):
		p.inv = maxf(p.inv, 1.0)
		if g.level.spike_hit(p.b):                  # l'invulnerabile non rimbalza sulle punte: lo si fa a mano
			p.b.vy = -920.0
	if g.run.label() != key:
		key = g.run.label()
		path.clear()
		done.clear()
		goal_obj = null
		node = Vector2i(-1, -1)
		still_t = 0.0
		boss_t = 0.0
	_log(dt)
	_fight(dt)
	if g.run.is_boss():
		if g.boss_state == 0:
			_hold("right", true)
			_hold("left", false)
			return false
		if g.boss_state == 1:
			boss_t += dt
			if g.boss != null and g.boss.state != boss_last:
				boss_last = g.boss.state
				seen[boss_last] = int(seen.get(boss_last, 0)) + 1
			_approach_boss(dt)
			return false
		if not seen.is_empty():
			print("[bot] boss abbattuto in %.0f s, stati visti %s" % [boss_t, str(seen)])
			seen.clear()
		if not g.portal.active:
			release()
			return false
	if p.slamming:
		return false
	_pick_goal()
	_use()
	_follow(dt)
	return false

func _hold(a: String, on: bool) -> void:
	if on:
		Input.action_press(a)
	else:
		Input.action_release(a)

func _pick_goal() -> void:
	var fight: Dictionary = g.director.tracker.fight
	var best := g.portal.position
	if not fight.is_empty():
		goal_obj = null
		var foes: Array = fight["foes"]
		var bd := 1.0e9
		best = g.player.position
		for e in foes:
			if is_instance_valid(e) and not e.dead and absf(e.b.x - g.player.b.x) < bd:
				bd = absf(e.b.x - g.player.b.x)
				best = e.position
	elif not g.run.is_boss() and _wanted(goal_obj):       # si resta sulla meta: inseguendo la più vicina si va avanti e indietro
		best = goal_obj.position
	elif not g.run.is_boss():
		goal_obj = null
		var bd := 1.0e9
		for it in g.interactables:
			if it.can_use() and not done.has(it) and not (it is ShopStand and g.run.ossa < it.price) and not (it is Chest and it.secret):
				var dd: float = it.position.distance_to(g.player.position)
				if dd < bd:
					bd = dd
					best = it.position
					goal_obj = it
		if bd >= 1.0e9:
			for c in g.checkpoints:
				if not c.on and not done.has(c):
					var dd: float = c.position.distance_to(g.player.position)
					if dd < bd:
						bd = dd
						best = c.position
						goal_obj = c
	if best.distance_to(goal) > 40.0:
		goal = best
		path.clear()
		best_rem = 99999
		still_t = 0.0

func _wanted(o: Variant) -> bool:
	if o == null or not is_instance_valid(o) or done.has(o):
		return false
	if o is Interact:
		return o.can_use() and not (o is ShopStand and g.run.ossa < o.price)
	return not o.on                                     # altare non ancora toccato

func _use() -> void:
	var it := g.focus_interact
	Input.action_release("use")
	if it != null and not done.has(it) and g.player.b.on_ground:
		done[it] = true
		if not (it is ShopStand and g.run.ossa < it.price):
			print("[bot] usa: %s (ossa %d)" % [it.label(), g.run.ossa])
			Input.action_press("use")

func _follow(dt: float) -> void:
	var p := g.player
	var b := p.b
	var d := g.level.data
	repath_t -= dt
	var cur := LevelCheck.node_at(d, Vector2(b.x, b.y)) if b.on_ground else node
	node = cur
	still_t += dt
	if b.on_ground and (path.is_empty() or not path.has(cur)) and repath_t <= 0.0:
		path = _route(Vector2(b.x, b.y), goal)
		repath_t = 0.4
		if path.is_empty():
			_give_up()
	var i := path.find(cur)
	if i >= 0 and path.size() - 1 - i < best_rem:        # si avanza: il percorso restante si accorcia
		best_rem = path.size() - 1 - i
		still_t = 0.0
	if g.args.has("trace"):
		trace_t += dt
		if trace_t > 0.25:
			trace_t = 0.0
			print("[bot] trace pos %.0f,%.0f suolo %s nodo %s meta %s indice %d percorso %s" % [b.x, b.y, str(b.on_ground), str(cur), str(goal), i, str(path.slice(maxi(0, i), maxi(0, i) + 5))])
	if path.is_empty() or i < 0 or i >= path.size() - 1:
		_walk(goal.x - b.x)
		_jump(dt, false)
		if still_t > 3.0:
			_teleport()
		return
	var next: Vector2i = path[i + 1]
	var j := i + 1
	while j + 1 < path.size() and path[j + 1].y == next.y and next.y == cur.y and absi(path[j + 1].x - path[j].x) == 1 and absi(path[j].x - path[j - 1].x) == 1:
		j += 1
	var target: Vector2i = path[j] if next.y == cur.y and absi(next.x - cur.x) == 1 else next
	var tx := target.x * 64.0 + 32.0
	_walk(tx - b.x)
	var up := next.y < cur.y
	var gap := absi(next.x - cur.x) > 1
	var through := next.y > cur.y and absi(next.x - cur.x) <= 1 and d.get_t(cur.x, cur.y) == LevelData.T_PLAT
	Input.action_release("down")
	if b.on_ground and through:                          # giu' attraverso una piattaforma sottile
		if g.level.on_thin_plat(b):
			Input.action_press("down")
			_jump(dt, true)
		else:
			_walk(cur.x * 64.0 + 32.0 - b.x)
			_jump(dt, false)
	elif b.on_ground and (up or gap):
		_jump(dt, true)
	elif not b.on_ground and b.vy > 60.0 and p.air_jumps > 0 and b.y > next.y * 64.0 - 20.0 and jump_t <= 0.0:
		Input.action_release("jump")
		_jump(dt, true)
	else:
		_jump(dt, false)
	if still_t > 3.0:
		_teleport()

func _walk(dx: float) -> void:
	_hold("right", dx > 12.0)
	_hold("left", dx < -12.0)

func _jump(dt: float, want: bool) -> void:
	if jump_t > 0.0:
		jump_t -= dt
		if jump_t <= 0.0:
			Input.action_release("jump")
		return
	if want:
		Input.action_press("jump")
		jump_t = 0.3

func _teleport() -> void:
	still_t = 0.0
	if path.is_empty():
		path = _route(g.player.position, goal)
	var i := path.find(node)
	var k := mini(path.size() - 1, maxi(0, i) + 2)
	if k < 0:
		_give_up()
		return
	var n: Vector2i = path[k]
	teleports += 1
	if g.args.has("trace"):
		print("[bot] spostato da %d,%d a %s (meta %d,%d)" % [int(g.player.b.x / 64.0), int(g.player.b.y / 64.0), str(n), int(goal.x / 64.0), int(goal.y / 64.0)])
	best_rem = maxi(0, path.size() - 1 - k)
	var p := g.player
	p.b.x = n.x * 64.0 + 32.0
	p.b.y = n.y * 64.0
	p.b.vx = 0.0
	p.b.vy = 0.0
	p.position = Vector2(p.b.x, p.b.y)
	p.reset_physics_interpolation()
	node = n

func _route(from_p: Vector2, to_p: Vector2) -> Array:
	var t0 := Time.get_ticks_usec()
	var out := LevelCheck.path(g.level.data, from_p, to_p)
	path_ms = maxf(path_ms, (Time.get_ticks_usec() - t0) / 1000.0)
	return out

func _give_up() -> void:
	print("[bot] senza percorso verso %d,%d da %d,%d (%s)" % [int(goal.x / 64.0), int(goal.y / 64.0), int(g.player.b.x / 64.0), int(g.player.b.y / 64.0), str(goal_obj)])
	if goal_obj != null:
		done[goal_obj] = true

# nemici vicini: fuoco, energia viola contro gli scudi e gli spettri, arcano ogni tanto
func _fight(dt: float) -> void:
	var b := g.player.b
	var near: Enemy = null
	var bd := 760.0
	for e in g.enemies:
		if e.dead or e.rise > 0.0 or e.state == "dormant":
			continue
		if e.untargetable:
			continue
		var dd: float = e.mid().distance_to(g.player.mid())
		var dy: float = absf(e.mid().y - g.player.mid().y)
		if dd < bd and (dy < 240.0 or dy < absf(e.b.x - b.x)):          # la mira automatica copre un cono di 45 gradi
			bd = dd
			near = e
	fire_t -= dt
	arc_t -= dt
	arcano_t -= dt
	if near == null:
		Input.action_release("fire")
		Input.action_release("arcane")
		return
	g.player.face = 1 if near.b.x > b.x else -1
	var hard := near.kind in ["shield", "ghost", "colossus"] or near is BossBase
	if fire_t <= 0.0:
		_hold("fire", true)
		fire_t = 0.36
	elif fire_t < 0.24:
		_hold("fire", false)
	if hard and arc_t <= 0.0 and g.player.mana > 40.0:
		_hold("arcane", true)
		arc_t = 2.0
	elif arc_t < 1.3:
		_hold("arcane", false)
	if g.run.arcano != "" and arcano_t <= 0.0:
		_hold("arcano", true)
		arcano_t = 3.0
	elif arcano_t < 2.8:
		_hold("arcano", false)

func _approach_boss(dt: float) -> void:
	if g.boss == null:
		return
	var b := g.player.b
	var x0: float = g.level.data.arena["x0"]
	var x1: float = g.level.data.arena["x1"]
	var bd: float = g.boss.b.x - b.x
	var dy: float = absf(g.boss.mid().y - g.player.mid().y)
	var keep := maxf(240.0, minf(dy * 1.2, 560.0))      # piu' il boss e' alto, piu' lontano ci si tiene
	if cross_t > 0.0:                                   # chiuso nell'angolo: si scavalca il boss verso il centro
		cross_t -= dt
		_walk((x0 + x1) * 0.5 - b.x)
		_jump(dt, b.on_ground)
		return
	if absf(bd) > keep + 80.0:
		_walk(bd)
	elif absf(bd) < keep - 80.0:
		var away := -bd if absf(bd) > 1.0 else 100.0
		if (away > 0.0 and b.x > x1 - 160.0) or (away < 0.0 and b.x < x0 + 160.0):
			cross_t = 1.1                               # sovrapposti, il bastone (118 px avanti) colpirebbe oltre il boss
		else:
			_walk(away)
	else:
		_walk(0.0)
	var jump_want := b.on_ground and g.boss.b.y < b.y - 150.0 and absf(bd) < 620.0
	_jump(dt, jump_want)

func _log(dt: float) -> void:
	log_t += dt
	if log_t < 10.0:
		return
	log_t = 0.0
	var r := g.run
	var boss := ""
	if g.boss_state == 1 and g.boss != null:
		boss = " BOSS %d/%d fase %d %s a %d px, visti %s" % [g.boss.hp, g.boss.max_hp, (g.boss as BossBase).phase if g.boss is BossBase else 0, g.boss.state, int(g.boss.b.x - g.player.b.x), str(seen)]
	var alive := 0
	for e in g.enemies:
		if not e.dead:
			alive += 1
	print("[bot] carico: vivi %d colpi %d trappole %d nodi %d processo %.1f ms fisica %.1f ms percorso %.1f ms" % [alive, g.projs.size(), g.traps.size(), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, path_ms])
	path_ms = 0.0
	print("[bot] %s tile %d,%d hp %d/%d mana %d ossa %d cenere %d nemici %d sale %d reliquie %s arcano %s%d poteri %s salti %d fps %d%s" % [r.label(), int(g.player.b.x / 64.0), int(g.player.b.y / 64.0), g.player.hp, g.player.max_hp, int(g.player.mana), r.ossa, r.cenere, r.kills, r.rooms_cleared, str(r.items), r.arcano, r.arcano_lvl, str(r.powers), teleports, int(Performance.get_monitor(Performance.TIME_FPS)), boss])
