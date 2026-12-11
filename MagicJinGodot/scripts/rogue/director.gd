class_name Director
extends Node
# Il regista della discesa: la avvia, passa da un livello all'altro, accende i boss, premia e chiude (morte o vittoria).

var g: Game
var tracker: RoomTracker
var pending := false           # cambio di livello gia' richiesto
var reward_t := -1.0           # attesa prima del premio di un boss

func setup(game: Game) -> void:
	g = game
	tracker = RoomTracker.new(game)

func start_run(seed_v: int = -1) -> void:
	var r := Run.new(seed_v)
	r.ossa = Meta.level("borsa") * 25
	r.rerolls = Meta.level("presagio")
	r.phoenix = Meta.level("fenice") > 0
	if g.args.has("floor"):                       # solo per le prove: --floor=2.1 (il livello 3 e' l'arena del boss)
		var a := String(g.args["floor"]).split(".")
		r.floor_i = clampi(int(a[0]) - 1, 0, Floors.COUNT - 1)
		if a.size() > 1:
			r.level_i = clampi(int(a[1]) - 1, 0, Floors.LEVELS_PER_FLOOR)
	g.run = r
	g.boons.clear()
	g.reset_stats()
	if Meta.level("grimorio") > 0:
		r.arcano = Arcana.random(r.rng)
		r.arcano_lvl = 1
	_load_stage(true)
	if g.hud != null:
		g.hud.hint_t = 16.0 if (Settings.hints and not g.args.has("nohint")) else 0.0
		g.hud.hp_disp = float(g.player.hp)
		g.hud.mana_disp = g.player.mana
	if Settings.dev:
		RogueDev.apply(g)                         # solo per le prove (--give, --cards, --near, --finish)

func _load_stage(fresh: bool) -> void:
	var r := g.run
	var d: LevelData = BossArenas.make(r) if r.is_boss() else DungeonGen.generate(r)
	var hp := g.player.hp
	var mana := g.player.mana
	StageLoader.apply(g, d)
	g.player.spawn(d.start_px)
	if not fresh:                                 # vita e anima restano quelle con cui si e' scesi
		g.player.hp = clampi(hp, 1, g.player.max_hp)
		g.player.mana = minf(mana, g.player.max_mana)
	if g.has_boon("raven"):
		Familiar.summon(g)
	g.respawn_pos = d.start_px
	g.relics = 0
	g.relics_total = 0
	g.banner_t = 0.0
	g.slow_t = 0.0
	g.update_camera(0.0, true)
	g.state = "play"
	pending = false
	reward_t = -1.0
	tracker.reset()
	if r.has("lanterna"):
		reveal_map()
	Sfx.set_mode(0)
	g.player.mouse_block = true
	Fx.I.flash(Color(0.0, 0.0, 0.0), 1.2)
	g.banner(r.label(), 3.4, _stage_line())
	if g.args.has("bot"):
		print("[discesa] %s  seme %d  tentativi %d  mappa %dx%d" % [r.label(), r.seed_v, DungeonGen.last_tries, d.w, d.h])

func _stage_line() -> String:
	var r := g.run
	var info := Floors.info(r.floor_i)
	if r.is_boss():
		return "Il portale si aprirà solo quando cadrà."
	if r.curse != "":
		return "%s · %s" % [info["name"], Choices.PATHS[r.curse][0]]
	return "%s. %s" % [info["name"], info["sub"]]

func tick(dt: float) -> void:
	g.run.time += dt
	if pending:                                   # il portale e' stato preso: il livello sta per cambiare
		return
	if g.run.is_boss():
		_boss_tick(dt)
	else:
		tracker.tick(dt)

# ---------- boss ----------
func _boss_tick(dt: float) -> void:
	var a := g.level.data.arena
	var p := g.player
	if g.boss_state == 0 and not p.dead and p.b.x > float(a["trigger"]) and p.b.on_ground:
		_wake_boss(a)
	if reward_t > 0.0:
		reward_t -= dt
		if reward_t <= 0.0:
			if g.state == "play" and not p.dead:
				_boss_reward()
			else:
				reward_t = 0.2

func _wake_boss(a: Dictionary) -> void:
	g.boss_state = 1
	for i in a["gates"]:
		g.gates[i].close()
	var kind: String = a["boss"]
	g.boss = g.spawn_enemy_at("boss" if kind == "king" else kind, a["spawn"], false)
	if g.args.has("bosshp"):                          # solo per le prove: --bosshp=3 allunga lo scontro e mostra tutti gli attacchi
		g.boss.max_hp = int(g.boss.max_hp * float(g.args["bosshp"]))
		g.boss.hp = g.boss.max_hp
	var sub := ""
	if g.boss is BossBase:
		sub = (g.boss as BossBase).subtitle
	g.banner(Floors.info(g.run.floor_i)["boss_name"], 3.0, sub)
	Sfx.set_mode(1)

func on_boss_down(b: BossBase) -> void:
	if g.run == null or g.boss_state == 2:
		return
	g.boss_state = 2
	for gt in g.gates:
		gt.open()
	Sfx.set_mode(0)
	for e in g.enemies:
		if e != b and e.summoned and not e.dead:
			e.rise = 0.0                      # anche chi sta ancora uscendo da terra se ne va col padrone
			e.hurt(999, {"spirit": true})
	for q in g.projs:
		if not q.owner_p and not q.dead:
			q.shot()
	for n in g.traps:
		if n is Eruption or n is Beam or n is BoneMine or (n is FirePool and not (n as FirePool).friendly):
			n.dead = true
	var r := g.run
	r.bosses += 1
	r.add_cenere(int(Floors.info(r.floor_i)["boss_cenere"]))
	RunFx.drop_ossa(g, b.mid(), 60 + 20 * r.floor_i)
	reward_t = 2.6

func _boss_reward() -> void:
	reward_t = -1.0
	g.player.heal(3)
	if g.run.floor_i >= Floors.COUNT - 1:
		_open_portal()
		return
	Choices.boss_reward(g, _open_portal)

func _open_portal() -> void:
	g.portal.open_now()
	g.banner("Il portale è aperto", 3.5)
	Sfx.play("gate", 0.7, 1.4)

# ---------- passaggi ----------
func on_portal() -> void:
	if pending or g.run == null:
		return
	var r := g.run
	if r.is_boss() and r.floor_i >= Floors.COUNT - 1:
		_finish("vittoria")
		return
	pending = true
	Sfx.play("boon", 0.7, 0.7)
	r.add_cenere(8)
	var first := r.level_i == 0 and not r.is_boss()
	r.advance()
	if first and not r.is_boss():
		var pick := func(curse: String) -> void:
			g.run.curse = curse
			_next.call_deferred()
		Choices.path_choice(g, pick)
	else:
		_next.call_deferred()

func _next() -> void:
	if g.run != null:
		_load_stage(false)

# ---------- morte e vittoria ----------
func on_death() -> void:
	var r := g.run
	if r.phoenix:
		r.phoenix = false
		g.player.revive()
		return
	if r.phoenix_relic:
		r.phoenix_relic = false
		g.player.revive()
		return
	_finish("morte")

func abandon() -> void:
	if g.run != null:
		_finish("abbandono")

func _finish(result: String) -> void:
	var r := g.run
	r.result = result
	if result == "vittoria":
		r.add_cenere(100)
		Sfx.play("win")
	g.score += r.rooms_cleared * 200 + r.bosses * 2000 + r.depth() * 500 + (5000 if result == "vittoria" else 0)
	g.new_record = g.score > Meta.best_score
	Meta.bank(r, g.score)
	g.state = "runover"
	Sfx.set_mode(0)
	if g.args.has("bot"):
		print("[discesa] fine: %s  profondita %d  cenere %d  nemici %d  boss %d  tempo %.1f" % [result, r.depth(), r.cenere, r.kills, r.bosses, r.time])

func leave_summary() -> void:
	g.to_title()
	g.screens.open_after_title("santuario")

# si lascia la discesa a meta' (menu principale, uscita dal gioco): la cenere raccolta va comunque al Santuario
func bank_run() -> void:
	var r := g.run
	if r == null or r.banked:
		return
	if r.result == "":
		r.result = "abbandono"
	Meta.bank(r, g.score)

# ---------- eventi ----------
func on_kill(e: Enemy) -> void:
	var r := g.run
	if r == null or e is BossBase:
		return
	r.kills += 1
	var elite := e.elite != ""
	if elite:
		r.elites += 1
	r.add_cenere(5 if elite else 1)
	var ossa := randi_range(2, 4) + r.floor_i
	if elite:
		ossa = randi_range(12, 18)
		if randf() < 0.35:
			g.drop(e.mid(), false, true)
	if e.kind == "colossus":
		ossa += 10
	if e.summoned and randf() > 0.3:
		ossa = 0
	if ossa > 0:
		RunFx.drop_ossa(g, e.mid(), ossa)
	if r.has("dente"):
		r.tooth += 1
		if r.tooth >= 20:
			r.tooth = 0
			g.player.heal(1)
			g.hud_note("Il dente del lupo ti guarisce", 1.8)

# la notte maledetta spegne la luce; nelle sale del Re (grandi e con luci rade) se ne dà un filo in più
func ambient_mul() -> Color:
	var m := Color.WHITE
	if g.run == null:
		return m
	if g.run.floor_i == 3 and not g.run.is_boss():
		m = Color(2.1, 2.3, 1.9)
	if g.run.curse == "notte":
		m *= Color(0.6, 0.6, 0.72)
	return m

func reveal_map() -> void:
	for room in g.level.data.rooms:
		room["seen"] = true
