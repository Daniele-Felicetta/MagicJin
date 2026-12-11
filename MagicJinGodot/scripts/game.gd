class_name Game
extends Node2D
# Coordinatore del gioco: costruisce il mondo, aggiorna tutte le entità a passo fisso e guida la camera.

var level: Level
var player: Witch
var fx: Fx
var backdrop: Backdrop
var cam: Camera2D
var world: Node2D
var canvas_mod: CanvasModulate
var post_mat: ShaderMaterial
var debris: Debris
var gate: Gate                 # la cancellata del boss nell'avventura (gates[0])
var gates: Array = []          # tutte le cancellate del livello (nella discesa anche quelle delle stanze sigillate)
var portal: Portal
var boss: Enemy
var boss_state := 0            # 0 = non iniziato, 1 = in corso, 2 = sconfitto
var run: Run                   # la discesa in corso (null nell'avventura classica)
var director: Director         # regista della discesa: piani, livelli, stanze, boss
var interactables: Array = []  # forzieri, bancarelle, grimori, fontane (discesa)
var focus_interact: Interact   # quello usabile a portata di mano (E o F)
var outdoor_k := 1.0           # discesa: quanto la strega e' all'aperto (luna, pioggia)
var enemies: Array = []
var projs: Array = []
var pickups: Array = []
var checkpoints: Array = []
var respawn_pos := Vector2.ZERO
var time := 0.0
var play_time := 0.0
var score := 0
var kills := 0
var zone_idx := -1
var damage_flash := 0.0
var note_text := ""
var note_t := 0.0
var banner_text := ""
var banner_sub := ""            # riga piccola sotto il cartiglio (la frase della zona)
var banner_t := 0.0
var banner_max := 1.0
var cam_pos := Vector2(960, 540)
var ambient := Color(0.24, 0.27, 0.42)
var ambient_target := Color(0.24, 0.27, 0.42)
var state := "play"
var slow_t := 0.0
var args := {}
var props: PropLayer
var fauna: Fauna
var fog: Fog
var moon: DirectionalLight2D
var floor_ref := 2048.0
var bolt_t := 99.0
var next_bolt := 9.0
var bolt_thunder := false
var real_t := 0.0
var perf_phys := 0
var perf_ticks := 0
var t_phys_end := 0
var perfmon: PerfMon
var glyph_warm: GlyphWarm
var hud: Hud
var screens: Screens
var post_rect: ColorRect
var view_rev := -1
var env: Environment
var relics := 0                # reliquie raccolte / presenti nel livello
var relics_total := 0
var deaths := 0
var dodges := 0                # schivate perfette (Passo d'ombra al momento giusto)
var combo := 0
var combo_t := 0.0
var combo_max := 0
var new_record := false
var lore_text := ""            # epitaffio mostrato vicino alle lapidi
var lore_a := 0.0
var lore_ep = null             # lapide di cui si sta leggendo il testo
var barrels: Array = []        # barili di polvere nera
var epitaphs: Array = []       # lapidi con epitaffio
var minions: Array = []        # servi d'ombra risvegliati dalla strega
var remains: Array = []        # resti degli scheletri caduti (si possono risvegliare)
var boons: Array = []          # doni scelti agli altari in questa partita
var familiar: Familiar         # corvo spettrale (dono)
var guardian: Colossus         # il Custode del Mausoleo (mini-boss)
var traps: Array = []          # getti di fiamma, pendoli e punte che cadono
var rain_k := 0.0              # intensita' della pioggia (solo nel cimitero)
var splash_acc := 0.0
var hood_acc := 0.0            # gocce che rimbalzano sul cappuccio della strega
var rain_slant := 0.2          # inclinazione della pioggia (raffiche di vento)
var boon_screen: BoonScreen

const AMBIENT := [
	Color(0.24, 0.27, 0.42),
	Color(0.15, 0.13, 0.23),
	Color(0.13, 0.15, 0.17),
	Color(0.12, 0.09, 0.17),
]

# nebbia per zona: densità, colore, foschia di fondo, altezza
const FOG_ZONES := [
	{"d": 0.4, "t": Color(0.75, 0.85, 1.0), "h": 0.04, "hgt": 200.0},
	{"d": 0.30, "t": Color(0.9, 0.85, 1.0), "h": 0.04, "hgt": 230.0},
	{"d": 0.26, "t": Color(0.9, 1.0, 0.95), "h": 0.04, "hgt": 230.0},
	{"d": 0.32, "t": Color(0.8, 1.0, 0.9), "h": 0.05, "hgt": 260.0},
]

func _ready() -> void:
	Inp.setup()
	_parse_args()
	Settings.dev = args.has("bot") or args.has("perf") or args.has("shot") or args.has("spawn") or args.has("tp") or args.has("state") or args.has("noai") or args.has("boon") or args.has("rogue") or args.has("cenere")
	Settings.G = self
	Settings.load_all()
	Meta.load_all()
	if args.has("cenere"):                      # solo per le prove: cenere al Santuario (non si salva)
		Meta.cenere = int(args["cenere"])
	Settings.apply_window()
	if args.has("fullscreen"):
		Settings.set_fullscreen(true, false)       # solo per le prove: schermo intero senza toccare le impostazioni salvate
	get_window().size_changed.connect(_on_win_size)
	View.apply(get_window())
	if args.has("ticks"):
		Engine.physics_ticks_per_second = int(args["ticks"])
	if args.has("bolt"):
		next_bolt = float(args["bolt"])        # per le prove: il primo fulmine arriva dopo questi secondi
	_build_world()
	director = Director.new()
	add_child(director)
	director.setup(self)
	Sfx.init(self)
	if args.has("mute"):
		Sfx.muted = true
	Settings.apply_game(self)
	new_game()
	if args.has("nohint") or not Settings.hints:
		hud.hint_t = 0.0
	Sfx.start_music()
	if not (args.has("play") or args.has("bot") or args.has("shot") or args.has("spawn") or args.has("rogue")):
		state = "title"
	if args.has("rogue"):                       # solo per le prove: --rogue=seme avvia subito una discesa
		start_rogue(int(args["rogue"]) if String(args["rogue"]).is_valid_int() else -1)
	if args.has("state"):
		state = args["state"]
	if args.has("offer"):                       # solo per le prove: apre subito la scelta del dono
		offer_boons()
	if args.has("hideclass") or args.has("propmask") or args.has("classes"):
		_dev_hide(String(args.get("hideclass", "")).split(","))

# Solo per le prove di prestazioni: --hideclass=TreeLayer,Prop:grave nasconde i nodi di quelle classi (o tipi di prop);
# --propmask=0 toglie i prop dalle luci
func _dev_hide(names: PackedStringArray) -> void:
	var count := 0
	if args.has("classes"):
		var hist := {}
		for n in find_children("*", "CanvasItem", true, false):
			var s0: Script = n.get_script()
			var c0: String = s0.get_global_name() if s0 != null else ""
			if c0 == "":
				c0 = n.get_class()
			if c0 == "Prop":
				c0 = "Prop:" + String(n.kind)
			hist[c0] = int(hist.get(c0, 0)) + 1
		print("[dev] classi: ", hist)
	for n in find_children("*", "CanvasItem", true, false):
		var s: Script = n.get_script()
		var cn: String = s.get_global_name() if s != null else ""
		if cn == "":
			cn = n.get_class()
		if names.has(cn) or (cn == "Prop" and names.has("Prop:" + String(n.kind))):
			(n as CanvasItem).visible = false
			count += 1
		if cn == "Prop" and args.has("propmask"):
			(n as CanvasItem).light_mask = int(args["propmask"])
	print("[dev] nascosti %d nodi (%s)" % [count, ",".join(names)])

func _parse_args() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			var kv := a.substr(2).split("=")
			args[kv[0]] = kv[1] if kv.size() > 1 else "1"

func _build_world() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_strength = 1.0
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 0.85
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	we.environment = env
	add_child(we)
	backdrop = Backdrop.new()
	add_child(backdrop)
	world = Node2D.new()
	world.name = "World"
	add_child(world)
	canvas_mod = CanvasModulate.new()
	canvas_mod.color = ambient
	world.add_child(canvas_mod)
	level = Level.new()
	world.add_child(level)
	fx = Fx.new()
	world.add_child(fx)
	fx.set_level(level)
	player = Witch.new()
	player.z_index = Cfg.Z_PLAYER
	world.add_child(player)
	player.setup(self)
	cam = Camera2D.new()
	cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	add_child(cam)
	cam.make_current()
	moon = DirectionalLight2D.new()
	moon.color = Color(0.5, 0.64, 1.0)
	moon.energy = 0.0
	moon.height = 0.45
	moon.rotation = deg_to_rad(30.0)
	world.add_child(moon)
	Prop.bake_on = not args.has("nobake")
	props = PropLayer.new()
	world.add_child(props)
	props.build(self)
	fauna = Fauna.new()
	world.add_child(fauna)
	fauna.setup(self)
	fog = Fog.new()
	world.add_child(fog)
	fog.visible = not args.has("nofog")
	fog.setup(level.terrain_view.occ_tex, Vector2(level.data.w, level.data.h))
	var post := CanvasLayer.new()
	post.layer = 100
	add_child(post)
	var pr := ColorRect.new()
	pr.size = View.size
	post_rect = pr
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post_mat = ShaderMaterial.new()
	post_mat.shader = load("res://shaders/post.gdshader")
	pr.material = post_mat
	post.add_child(pr)
	var hl := CanvasLayer.new()
	hl.layer = 120
	add_child(hl)
	hud = Hud.new()
	hud.g = self
	hl.add_child(hud)
	var sl := CanvasLayer.new()
	sl.layer = 130
	add_child(sl)
	screens = Screens.new()
	sl.add_child(screens)
	screens.setup(self)
	boon_screen = BoonScreen.new()
	boon_screen.g = self
	sl.add_child(boon_screen)
	if not args.has("nowarm"):
		glyph_warm = GlyphWarm.new()
		sl.add_child(glyph_warm)
	perfmon = PerfMon.new()
	add_child(perfmon)
	perfmon.setup(self)

func _start_bot() -> void:
	if args.has("bot"):
		var b := Bot.new()
		add_child(b)
		b.setup(self, args["bot"])
	if args.has("speed"):
		Engine.time_scale = float(args["speed"])
	if args.has("zoom"):
		var z := float(args["zoom"])
		cam.zoom = Vector2(z, z)

func new_game() -> void:
	run = null
	if level.data.rogue:                          # si torna dalla discesa: ricarica il livello dell'avventura
		StageLoader.apply(self, LevelData.new())
	else:
		WorldBuilder.clear(self)
		fx.clear()
		WorldBuilder.populate(self)
	reset_stats()
	banner_t = 0.0
	slow_t = 0.0
	respawn_pos = level.data.start_px
	if args.has("tp"):
		var tx := int(args["tp"])
		respawn_pos = Vector2(tx * 64 + 32, level.data.surface_y(level.data.surface_hb(tx)))
	player.spawn(respawn_pos)
	_dev_spawn()
	if args.has("opensecrets"):                 # solo per le prove: apre subito tutti i muri incrinati
		for i in level.data.secret_walls.size():
			level.open_secrets_near(level.secret_center(i), 1.0)
	update_camera(0.0, true)
	floor_ref = respawn_pos.y
	state = "play"
	zone_idx = -1
	if hud != null:
		hud.hint_t = 0.0 if (args.has("nohint") or not Settings.hints) else 16.0
		hud.hp_disp = float(player.hp)
		hud.mana_disp = player.mana
	_start_bot()

# contatori di una partita (avventura o discesa) azzerati
func reset_stats() -> void:
	score = 0
	kills = 0
	deaths = 0
	dodges = 0
	relics = 0
	relics_total = level.data.relics.size()
	combo = 0
	combo_t = 0.0
	combo_max = 0
	new_record = false
	boons.clear()
	play_time = 0.0

# nuova discesa roguelite (dal titolo)
func start_rogue(seed_v: int = -1) -> void:
	director.start_run(seed_v)

# Solo per le prove: fa scoppiare subito una magia 260 px davanti alla strega (evento "boom" del bot)
func dev_boom(k: String) -> void:
	if k == "kill":             # prova: uccide tutti i nemici vivi (per vedere gli effetti di morte)
		for e in enemies:
			if not e.dead:
				e.hurt(99, {"from_x": player.b.x})
		return
	if k == "tongue":           # prova: solo una lingua di fuoco lunga e ferma
		Fx.I.x.tongue_burst(player.mid() + Vector2(260.0, 40.0), 1, 160.0, 60.0, 3.0, 0, 0.0)
		return
	var p := Proj.new()
	p.setup(self, k, true, player.mid() + Vector2(260.0, -10.0), Vector2.ZERO, 16.0 if k == "fire" else 30.0, 3, 1.0, {"power": 1.0})
	add_proj(p)
	if k == "fire":
		p._explode()
	else:
		p._on_world()

# Solo per le prove: --spawn=warrior,archer,shield,boss mette i nemici in fila davanti alla strega
func _dev_spawn() -> void:
	if args.has("boon"):                        # solo per le prove: --boon=raven,echo,... concede subito quei doni
		for id in String(args["boon"]).split(","):
			Boons.apply(self, id)
	if args.has("noenemies"):                   # solo per le prove: nessun nemico (la mira automatica non devia i colpi)
		for e in enemies:
			e.queue_free()
		enemies.clear()
	if not args.has("spawn"):
		return
	for e in enemies:
		e.queue_free()
	enemies.clear()
	var tx := int(respawn_pos.x / 64.0) + 3
	var hb := level.data.surface_hb(tx)
	for k in String(args["spawn"]).split(","):
		var e := spawn_enemy(k, tx, level.data.surface_hb(tx), false)
		if k == "boss":
			e.rise = 0.0
			tx += 3
		tx += 3

# ---------- servizi per le entità ----------
func mouse_world() -> Vector2:
	return get_global_mouse_position()

func wind_at(p: Vector2) -> Vector2:
	var open_air := p.x < 64 * 64
	if level.data.rogue:
		open_air = level.data.outdoor_at(p.x, p.y)
	var base := 70.0 if open_air else 18.0
	return Vector2(sin(time * 0.55 + p.x * 0.0013) * 55.0 + base, 0.0)

func hud_note(s: String, dur: float = 1.2) -> void:
	note_text = s
	note_t = dur

func has_boon(id: String) -> bool:
	return boons.has(id)

# l'altare offre tre doni: il gioco si ferma finche' la strega non ne sceglie uno
func offer_boons() -> void:
	var list := Boons.offer(self)
	if list.is_empty() or state != "play":
		return
	boon_screen.open(list)

# resti di uno scheletro caduto: per un po' si possono risvegliare (E)
func add_remains(feet: Vector2) -> void:
	while remains.size() >= 8:
		var o = remains.pop_front()
		if is_instance_valid(o):
			o.queue_free()
	var r := Remains.new()
	world.add_child(r)
	r.setup(self, feet)
	remains.append(r)
	if not Minions.tip_done and state == "play":
		Minions.tip_done = true
		hud_note("Premi  E  vicino ai resti per risvegliarli come servi", 4.0)

func banner(s: String, dur: float = 2.6, sub: String = "") -> void:
	banner_text = s
	banner_sub = sub
	banner_t = dur
	banner_max = dur

func add_proj(p: Proj) -> void:
	world.add_child(p)
	projs.append(p)

func spawn_enemy(kind: String, tx: int, hb: int, dormant: bool) -> Enemy:
	return spawn_enemy_at(kind, Vector2(tx * 64 + 32, level.data.surface_y(hb)), dormant)

func spawn_enemy_at(kind: String, feet: Vector2, dormant: bool) -> Enemy:
	var e := EnemyFactory.make(self, kind, feet, dormant)
	enemies.append(e)
	if run != null:
		run.toughen(e)
	return e

func drop(pos: Vector2, mana: bool, hp: bool) -> void:
	if mana:
		var p := Pickup.new()
		world.add_child(p)
		p.setup(self, "mana", pos, false)
		pickups.append(p)
	if hp:
		var h := Pickup.new()
		world.add_child(h)
		h.setup(self, "hp", pos + Vector2(randf_range(-24, 24), 0), false)
		pickups.append(h)

func win() -> void:
	if state != "play":
		return
	state = "win"
	Sfx.play("win")
	score += relics * 1000 + (1500 if deaths == 0 else 0)
	new_record = score > Settings.best_score
	if new_record:
		Settings.best_score = score
		Settings.best_time = play_time
		Settings.best_relics = relics
		Settings.save()

# titolo del finale in base a come e' andata
func rank_name() -> String:
	var pts := relics * 2 + (3 if deaths == 0 else (1 if deaths < 3 else 0)) + (2 if play_time < 480.0 else (1 if play_time < 720.0 else 0)) + (1 if combo_max >= 8 else 0) + (1 if dodges >= 4 else 0)
	if pts >= 11:
		return "Arcilich"
	if pts >= 7:
		return "Necromante"
	if pts >= 4:
		return "Evocatrice"
	return "Apprendista delle ombre"

# add_score: i punti dei nemici contano il moltiplicatore di combo
func add_kill(base: int) -> void:
	combo += 1
	combo_t = 3.4
	combo_max = maxi(combo_max, combo)
	score += base * combo_mult()
	if combo >= 3 and combo % 3 == 0:
		hud_note("Combo  x%d" % combo_mult())

func combo_mult() -> int:
	return clampi(1 + combo / 3, 1, 5)

func combo_break() -> void:
	combo = 0
	combo_t = 0.0

func respawn_player() -> void:
	if boss_state == 1:
		_reset_boss()
	for p in projs.duplicate():
		if not p.owner_p:
			p.queue_free()
			projs.erase(p)
	Minions.clear(self)
	player.spawn(respawn_pos)
	update_camera(0.0, true)
	state = "play"

func _reset_boss() -> void:
	for e in enemies.duplicate():
		if e == boss or e.summoned:
			e.queue_free()
			enemies.erase(e)
	gate.open()
	boss_state = 0
	boss = null
	Sfx.set_mode(0)

func _boss_logic() -> void:
	var p := player
	if boss_state == 0 and not p.dead and p.b.x > level.data.arena["trigger"] and p.b.on_ground:
		boss_state = 1
		gate.close()
		boss = spawn_enemy("boss", level.data.boss_tx, 8, false) as Boss
		banner("Il Re delle Ossa", 3.0)
		Sfx.set_mode(1)
	elif boss_state == 1 and boss != null and boss.dead:
		boss_state = 2
		gate.open()
		portal.active = true
		Sfx.set_mode(0)
		for e in enemies:
			if e.summoned:
				e.hurt(999, {})
		banner("Il portale è aperto", 3.5)

# la strega e' entrata nel portale: fine dell'avventura, oppure il piano successivo della discesa
func portal_entered() -> void:
	if run != null:
		director.on_portal()
	else:
		win()

# ---------- ciclo ----------
func begin_play() -> void:
	state = "play"
	zone_idx = -1                  # dal titolo si entra nella prima zona: il suo cartiglio compare, come in una partita nuova
	hud.hint_t = 16.0 if (Settings.hints and not args.has("nohint")) else 0.0
	player.mouse_block = true

func resume() -> void:
	state = "play"
	player.mouse_block = true

func restart() -> void:
	new_game()
	state = "play"
	player.mouse_block = true

func to_title() -> void:
	new_game()
	state = "title"

# dal menu di pausa della discesa: la cenere si salva, poi titolo o uscita
func leave_run() -> void:
	director.bank_run()
	to_title()

func quit_game() -> void:
	director.bank_run()
	get_tree().quit()

# chiusura della finestra a meta' discesa: la cenere raccolta non va persa
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and director != null:
		director.bank_run()

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_F11:
		var fs := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		Settings.set_fullscreen(not fs)

# titolo, pausa e impostazioni sono gestiti da Screens (menu); qui restano gioco, morte e vittoria
func _handle_input() -> void:
	if Inp.pressed("mute"):
		Sfx.toggle_mute()
		hud_note("Audio disattivato" if Sfx.muted else "Audio attivato")
	match state:
		"play":
			if Inp.pressed("pause"):
				state = "paused"
		"dead":
			if Inp.pressed("start"):
				respawn_player()
		"win":
			if Inp.pressed("start"):
				new_game()
				state = "title"
		"runover":
			if not screens.summary_ready():
				return
			if Inp.pressed("start"):
				director.leave_summary()
			elif Inp.pressed("back"):
				to_title()

func _physics_process(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	if perfmon != null and perfmon.phys_in_frame == 0:
		perfmon.gap_a += t0 - perfmon.t_post
	_physics_step(dt)
	var t1 := Time.get_ticks_usec()
	perf_phys += t1 - t0
	perf_ticks += 1
	t_phys_end = t1
	if perfmon != null:
		perfmon.phys_in_frame += 1

func _physics_step(dt: float) -> void:
	if state == "paused":
		Sfx.update_music(dt)
		return
	time += dt
	if state == "title":
		player.input_on = false
		player.tick(dt)
		fx.tick(dt)
		props.tick(dt)
		fauna.tick(dt)
		update_camera(dt, false)
		_update_ambient(dt)
		return
	player.input_on = true
	if state != "play":
		fx.tick(dt)
		props.tick(dt)
		fauna.tick(dt)
		Sfx.update_music(dt)
		return
	if fx.freeze_t > 0.0:
		fx.freeze_t -= dt
		player.latch_presses()     # il fermo immagine non legge i tasti: salto, scatto e risveglio premuti ora si tengono per la ripresa
		return
	var sdt := dt
	if slow_t > 0.0:
		slow_t -= dt
		sdt = dt * 0.3
	play_time += sdt
	_update_focus()
	player.tick(sdt)
	var alive_e: Array = []
	for e in enemies:
		if e.freeze_t > 0.0:                       # congelato: quasi immobile
			e.freeze_t -= sdt
			e.tick(sdt * 0.06)
			e.modulate = Color(0.55, 0.8, 1.5) if e.freeze_t > 0.0 else Color.WHITE
		else:
			e.tick(sdt * e.time_mul)
		if e.elite_fx != null and not e.dead:
			e.elite_fx.tick(sdt)
		if e.dead:
			e.queue_free()
		else:
			alive_e.append(e)
	enemies = alive_e
	for p in projs:
		p.tick(sdt)
	var alive: Array = []
	for p in projs:
		if p.dead:
			p.queue_free()
		else:
			alive.append(p)
	projs = alive
	Minions.tick_all(self, sdt)
	Traps.tick_all(self, sdt)
	if familiar != null:
		familiar.tick(sdt)
	var keep: Array = []
	for k in pickups:
		k.tick(sdt)
		if k.dead:
			k.queue_free()
		else:
			keep.append(k)
	pickups = keep
	var bk: Array = []
	for b in barrels:
		b.tick(sdt)
		if b.dead:
			b.queue_free()
		else:
			bk.append(b)
	barrels = bk
	_tick_lore(sdt)
	for c in checkpoints:
		c.tick(sdt)
	for it in interactables:
		it.tick(sdt)
	portal.tick(sdt)
	for gt in gates:
		gt.tick(sdt)
	debris.tick(sdt)
	if run != null:
		director.tick(sdt)
	else:
		_boss_logic()
	fx.tick(sdt)
	props.tick(sdt)
	fauna.tick(sdt)
	if player.b.on_ground:
		floor_ref = U.damp(floor_ref, player.b.y, 3.0, sdt)
	update_camera(sdt, false)
	_update_ambient(sdt)
	Sfx.update_music(dt)
	if note_t > 0.0:
		note_t -= dt
	if banner_t > 0.0:
		banner_t -= dt
	damage_flash = maxf(0.0, damage_flash - dt * 2.5)
	if combo_t > 0.0:
		combo_t -= sdt
		if combo_t <= 0.0:
			combo = 0
	if player.dead and player.dead_t > 1.6:
		deaths += 1
		combo_break()
		if run != null:
			director.on_death()
		else:
			state = "dead"

# l'oggetto della discesa piu' vicino che si puo' usare
func _update_focus() -> void:
	focus_interact = null
	if player.dead:
		return
	var bd := 1.0e9
	for it in interactables:
		if it.can_use() and it.in_reach(player):
			var d := absf(it.position.x - player.b.x)
			if d < bd:
				bd = d
				focus_interact = it

# epitaffi: vicino a una lapide compare il suo testo; quando ci si allontana sfuma
func _tick_lore(dt: float) -> void:
	var best = null
	var bd := 150.0
	for ep in epitaphs:
		ep.tick(dt)
		var d := absf(ep.position.x - player.b.x)
		if d < bd and absf(ep.position.y - player.b.y) < 240.0:
			bd = d
			best = ep
	if best != null:
		if best != lore_ep:
			lore_ep = best
			lore_text = best.text
			Sfx.play("whisper", 0.55)
		lore_a = minf(1.0, lore_a + dt * 3.0)
	else:
		lore_ep = null
		lore_a = maxf(0.0, lore_a - dt * 2.0)

func update_camera(dt: float, snap: bool) -> void:
	var p := player
	var lead := 104.0 + maxf(View.size.x - 1920.0, 0.0) * 0.07      # con lo schermo largo si guarda un po' piu' avanti
	var target := Vector2(p.b.x + p.face * lead, p.b.y - p.b.h * 0.5 - 86.0)
	var zf := cam.zoom.x
	var hv := View.size * 0.5 / zf
	var ww := level.world_w
	var wh := level.world_h
	if snap:
		cam_pos = target
	else:
		cam_pos.x += (target.x - cam_pos.x) * (1.0 - exp(-5.0 * dt))
		var ky := 7.0 if target.y > cam_pos.y else 4.0
		cam_pos.y += (target.y - cam_pos.y) * (1.0 - exp(-ky * dt))
	# se il livello e' piu' piccolo del campo visivo (arene, schermi larghissimi) lo si centra
	cam_pos.x = clampf(cam_pos.x, hv.x, ww - hv.x) if ww > hv.x * 2.0 else ww * 0.5
	cam_pos.y = clampf(cam_pos.y, hv.y, wh - hv.y) if wh > hv.y * 2.0 else wh * 0.5
	cam.position = cam_pos

func _update_ambient(dt: float) -> void:
	var z := level.data.theme_at(player.b.x, player.b.y - 60.0)
	if z != zone_idx:
		zone_idx = z
		ambient_target = AMBIENT[z] * (director.ambient_mul() if run != null else Color.WHITE)
		# cartiglio con il nome della zona appena entrati (come nella versione web); dopo l'inizio del boss non serve
		if state == "play" and boss_state == 0 and run == null:
			banner(level.data.zones[z][1], 2.6, level.data.zones[z][3])
	ambient = ambient.lerp(ambient_target, 1.0 - exp(-1.5 * dt))
	# luce lunare solo all'aperto, nebbia diversa per zona
	var moon_k := 1.0 - U.smooth(58.0 * 64.0, 66.0 * 64.0, player.b.x)
	if level.data.rogue:
		outdoor_k = U.damp(outdoor_k, 1.0 if level.data.outdoor_at(player.b.x, player.b.y - 60.0) else 0.0, 2.0, dt)
		moon_k = outdoor_k
	moon.energy = 0.6 * moon_k
	backdrop.gloom = 1.0 - moon_k
	var fz: Dictionary = FOG_ZONES[z]
	var k := 1.0 - exp(-1.2 * dt)
	fog.density = lerpf(fog.density, fz["d"], k)
	fog.tint = fog.tint.lerp(fz["t"], k)
	fog.haze = lerpf(fog.haze, fz["h"], k)
	fog.height = lerpf(fog.height, fz["hgt"], k)
	_update_lightning(dt, moon_k)
	_update_rain(dt, moon_k)

# Pioggia nel cimitero: l'intensita' va e viene (a tratti una pioggerella, a tratti uno scroscio, con i lampi si rinforza);
# suono, schizzi e cerchi sul terreno, gocce che rimbalzano sul cappuccio. Le gocce che cadono sono nello shader finale.
func _update_rain(dt: float, moon_k: float) -> void:
	var storm := 0.56 + 0.44 * sin(time * 0.11) * sin(time * 0.047 + 1.3) + 0.12 * sin(time * 0.31 + 0.7)
	if bolt_t < 0.9:
		storm += 0.3
	rain_k = U.damp(rain_k, moon_k * clampf(storm, 0.18, 1.0), 1.5, dt)
	rain_slant = 0.17 + 0.09 * sin(time * 0.23) + 0.05 * sin(time * 0.71 + 2.0)
	Sfx.set_rain(rain_k)
	if rain_k < 0.05:
		return
	splash_acc += dt * 34.0 * rain_k
	while splash_acc >= 1.0:
		splash_acc -= 1.0
		var sx := cam_pos.x + randf_range(-1100.0, 1100.0)
		var sy := level.floor_below(sx, floor_ref - 420.0, 14)
		if sy > 0.0:
			var sp := Vector2(sx, sy - 1.5)
			Fx.I.add_l.spawn(sp, Vector2(randf_range(-55.0, 55.0), randf_range(-300.0, -140.0)), 0.3, 2.6, 0.8, Color(0.8, 0.92, 1.3, 0.85), Color(0.7, 0.85, 1.2, 0.0), 0.0, 1100.0, 1, false)
			if randf() < 0.45:
				Fx.I.x.ripple(sp, randf_range(12.0, 24.0), randf_range(0.35, 0.55))
	if player.dead:
		return
	hood_acc += dt * 7.0 * rain_k
	while hood_acc >= 1.0:
		hood_acc -= 1.0
		var hp := Vector2(player.b.x + randf_range(-14.0, 14.0), player.b.y - player.b.h + 6.0)
		Fx.I.add_l.spawn(hp, Vector2(randf_range(-90.0, 90.0), randf_range(-190.0, -70.0)), 0.22, 2.6, 0.8, Color(0.8, 0.9, 1.3, 0.6), Color(0.7, 0.85, 1.2, 0.0), 0.0, 900.0, 0, false)

# Lampi nel cimitero: lampeggio doppio del cielo e dell'ambiente, tuono in ritardo
func _update_lightning(dt: float, moon_k: float) -> void:
	next_bolt -= dt
	if next_bolt <= 0.0 and moon_k > 0.9:
		next_bolt = randf_range(16.0, 30.0)
		bolt_t = 0.0
		bolt_thunder = true
		backdrop.strike()
	var inten := 0.0
	if bolt_t < 0.9:
		bolt_t += dt
		inten = maxf(maxf(1.0 - bolt_t * 5.0, 0.0), maxf(0.9 - absf(bolt_t - 0.22) * 9.0, 0.0)) * (1.0 - bolt_t / 0.9)
		if bolt_thunder and bolt_t > 0.5:
			bolt_thunder = false
			Sfx.play("thunder", 0.5, 1.0)
	backdrop.flash = inten * 0.8
	canvas_mod.color = ambient + Color(0.28, 0.3, 0.42, 0.0) * inten * moon_k

func _on_win_size() -> void:
	View.apply(get_window())

# la finestra ha cambiato forma (schermo intero, ridimensionamento): adatta tutto cio' che dipende dal campo visivo
func _on_view() -> void:
	view_rev = View.rev
	if args.has("shot") or args.has("perf"):
		print("[dev] campo visivo %s  finestra %s  modo %d" % [str(View.size), str(get_window().size), get_window().mode])
	if post_rect != null:
		post_rect.size = View.size
		post_mat.set_shader_parameter("aspect", View.size.x / View.size.y)
		post_mat.set_shader_parameter("view_px", View.size)
	backdrop.set_view(View.size)
	hud.size = View.size
	screens.size = View.size
	boon_screen.size = View.size
	perfmon.place()
	if glyph_warm != null:
		glyph_warm.restart()      # la scala del testo e' cambiata: i caratteri vanno rasterizzati di nuovo
	if state != "play":
		screens.queue_redraw()
	cam.offset = Vector2.ZERO
	update_camera(0.0, true)

func _process(_dt: float) -> void:
	if view_rev != View.rev:
		_on_view()
	_handle_input()
	cam.offset = fx.shake_offset()
	# i disegni si rifanno una volta per immagine (non a ogni passo di fisica) e solo vicino alla camera
	var half := View.size * 0.5 / cam.zoom.x + Vector2(300.0, 300.0)
	Redraw.update_stride()
	Redraw.flush(Rect2(cam_pos + cam.offset - half, half * 2.0))
	backdrop.update_cam(cam_pos, time)
	fog.update_view(cam_pos + cam.offset, cam.zoom.x, time, floor_ref)
	var hp_low := 1.0 if (player.hp <= 2 and not player.dead) else 0.0
	post_mat.set_shader_parameter("damage", damage_flash)
	post_mat.set_shader_parameter("lowhp", hp_low)
	post_mat.set_shader_parameter("rain", rain_k)
	post_mat.set_shader_parameter("rain_slant", rain_slant)
	post_mat.set_shader_parameter("cam_world", cam_pos + cam.offset)
	post_mat.set_shader_parameter("view_world", View.size / cam.zoom.x)
	post_mat.set_shader_parameter("pulse", 0.5 + 0.5 * sin(time * 7.0) if hp_low > 0.0 else 0.0)
	post_mat.set_shader_parameter("flash", Color(fx.flash_c.r, fx.flash_c.g, fx.flash_c.b, clampf(fx.flash_a, 0.0, 1.0)))
	real_t += _dt
	if args.has("perf") and real_t > float(args["perf"]):
		print("[perf] frames=%d" % Engine.get_frames_drawn())
		get_tree().quit()
	if args.has("shot") and real_t > float(args.get("shot_t", "2.0")):
		Shot.save(get_viewport(), args["shot"])
		get_tree().quit()
