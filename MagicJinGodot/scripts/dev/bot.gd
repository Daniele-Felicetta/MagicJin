class_name Bot
extends Node
# Pilota automatico di prova: esegue una sequenza temporizzata di input e scatta screenshot.

var g: Game
var events: Array = []     # [tempo, tipo, valore]
var idx := 0
var t := 0.0
var quit_t := 99.0
var auto := false
var jump_hold := 0.0
var fire_t := 0.0
var arc_t := 0.0
var raise_t := 0.0
var log_t := 0.0
var stuck_t := 0.0
var last_x := 0.0
var last_y := 0.0
var back_t := 0.0          # se resta bloccato in un vicolo cieco torna indietro per un po'
var deaths := 0
var dead_wait := 0.0
var last_state := ""
var trace_t := 0.0
var rogue: RogueBot

func setup(game: Game, script_name: String) -> void:
	g = game
	match script_name:
		"showcase":
			events = [
				[1.2, "shot", "pose_idle"], [1.3, "press", "right"], [2.4, "shot", "pose_run"],
				[2.5, "release", "right"], [2.55, "press", "jump"], [2.6, "release", "jump"],
				[2.8, "shot", "pose_jump"], [3.4, "shot", "pose_fall"], [4.0, "press", "fire"],
				[4.12, "release", "fire"], [4.18, "shot", "pose_cast"], [4.6, "press", "arcane"],
				[5.6, "shot", "pose_charge"], [5.7, "release", "arcane"], [5.85, "shot", "pose_arcane"],
			]
			quit_t = 6.2
		"walk":
			events = [[0.5, "press", "right"], [1.5, "press", "jump"], [1.55, "release", "jump"], [3.0, "press", "fire"], [3.1, "release", "fire"]]
			quit_t = float(g.args.get("quit", "8.0"))
		"seq":
			# sequenza a mano: --seq="0.5:press:jump,0.9:release:jump,1.0:shot:nome"  (tempo:tipo:valore)
			for part in String(g.args.get("seq", "")).split(","):
				var f := part.split(":")
				if f.size() == 3:
					events.append([float(f[0]), f[1], f[2]])
			events.sort_custom(func(a, b): return a[0] < b[0])
			quit_t = float(g.args.get("quit", "6.0"))
		"auto":
			auto = true
			quit_t = float(g.args.get("quit", "120"))
		_:
			pass

func _physics_process(dt: float) -> void:
	t += dt
	if not auto and g.args.has("trace"):
		trace_t += dt
		if trace_t >= 0.05:
			trace_t = 0.0
			var p := g.player
			var en := ""
			for e in g.enemies:
				if not e.dead and absf(e.b.x - p.b.x) < 1400.0 and en.length() < 120:
					en += " [%s x=%.0f %s]" % [e.kind, e.b.x, e.state]
			print("[trace] t=%.2f x=%.0f y=%.0f vx=%.0f vy=%.0f suolo=%s salto_aria=%d scatto=%.2f muro=%s hp=%d mana=%d proiettili=%d%s" % [t, p.b.x, p.b.y, p.b.vx, p.b.vy, str(p.b.on_ground), p.air_jumps, p.dash_t, str(p.wall_slide), p.hp, int(p.mana), g.projs.size(), en])
	if auto:
		_auto(dt)
	while idx < events.size() and events[idx][0] <= t:
		var e: Array = events[idx]
		idx += 1
		match e[1]:
			"press":
				Input.action_press(e[2])
			"release":
				Input.action_release(e[2])
			"shot":
				Shot.save(get_viewport(), e[2])
			"boom":                       # prova: scoppia subito una magia ("fire" o "arcane") 260 px davanti alla strega
				g.dev_boom(String(e[2]))
	if t >= quit_t:
		get_tree().quit()

# Pilota automatico: corre a destra, salta buche/spuntoni/muri, spara ai nemici davanti. Serve a provare il livello.
func _auto(dt: float) -> void:
	var p := g.player
	if g.state != last_state:
		print("[bot] stato %s -> %s (t=%.1f, tile %d)" % [last_state, g.state, t, int(p.b.x / 64.0)])
		last_state = g.state
	if g.state == "dead":
		dead_wait += dt
		if dead_wait > 1.0:
			dead_wait = 0.0
			deaths += 1
			g.respawn_player()
		return
	if g.state == "boon":                      # davanti a un altare sceglie un dono a caso
		dead_wait += dt
		if dead_wait > 0.8:
			dead_wait = 0.0
			print("[bot] doni offerti: %s" % str(g.boon_screen.offers))
			g.boon_screen.pick(randi() % g.boon_screen.offers.size())
		return
	if g.run != null:                          # discesa roguelite: la guida RogueBot
		if rogue == null:
			rogue = RogueBot.new(g)
		if rogue.tick(dt):
			get_tree().quit()
		return
	if g.state != "play":
		return
	var lv := g.level
	var b := p.b
	if g.args.has("god"):
		p.inv = maxf(p.inv, 1.0)
	if g.boss_state == 1 and g.boss != null and not g.boss.dead:
		_boss_fight(dt)
		return
	if back_t > 0.0:
		back_t -= dt
		Input.action_release("right")
		Input.action_press("left")
	else:
		Input.action_release("left")
		Input.action_press("right")
	var ty := floori((b.y - 1.0) / 64.0)
	var tx_a := floori((b.x + 56.0) / 64.0)
	var tx_b := floori((b.x + 100.0) / 64.0)
	var want := false
	if lv.solid_at(tx_a, ty) or lv.solid_at(tx_a, ty - 1):
		want = true
	elif lv.solid_at(tx_a, ty - 2) and b.on_ground:
		want = true          # soffitto basso davanti (es. la camera segreta aperta): meglio salirci sopra che infilarsi
	if b.on_ground:
		for k in range(0, 4):
			var tx := floori((b.x + 40.0 + k * 52.0) / 64.0)
			for r in range(ty, ty + 4):
				if lv.data.get_t(tx, r) == LevelData.T_SPIKE:
					want = true
		if not (lv.ground_at(tx_b, ty + 1) or lv.ground_at(tx_b, ty + 2)):
			want = true
	if want and b.on_ground and jump_hold <= 0.0:
		Input.action_press("jump")
		jump_hold = 0.32
	elif not b.on_ground and b.vy > 0.0 and p.air_jumps > 0 and jump_hold <= 0.0:
		# c'è terra raggiungibile cadendo? (più è profonda, più lontano si può atterrare)
		var below := false
		for k in range(1, 9):
			var reach := 80.0 * sqrt(float(k))
			for dx in [-10.0, 30.0, 70.0, 110.0, 150.0, 190.0, 230.0]:
				if dx <= reach and lv.ground_at(floori((b.x + dx) / 64.0), ty + k):
					below = true
		if not below:
			Input.action_release("jump")
			Input.action_press("jump")
			jump_hold = 0.3
	if jump_hold > 0.0:
		jump_hold -= dt
		if jump_hold <= 0.0:
			Input.action_release("jump")
	raise_t -= dt
	if raise_t <= 0.0 and Minions.nearest_remains(g, p) != null and p.mana >= 55.0:
		Input.action_press("raise")        # il pilota risveglia i resti: prova anche i servi nel livello intero
		raise_t = 2.0
	elif raise_t < 1.9:
		Input.action_release("raise")
	fire_t -= dt
	arc_t -= dt
	var target := false
	var shield := false
	for e in g.enemies:
		if e.dead or e.rise > 0.0:
			continue
		var dx: float = e.b.x - b.x
		if dx > 30.0 and dx < 720.0 and absf(e.b.y - b.y) < 220.0:
			target = true
			if e.kind == "shield" or e.kind == "ghost" or e.kind == "colossus":
				shield = true
	if target and fire_t <= 0.0:
		Input.action_press("arcane" if shield else "fire")
		fire_t = 0.42
	elif fire_t < 0.3:
		Input.action_release("fire")
		if g.boss_state != 1:
			Input.action_release("arcane")
	if g.boss_state == 1 and arc_t <= 0.0 and p.mana > 50.0:
		Input.action_press("arcane")
		arc_t = 2.5
	elif arc_t < 1.7:
		Input.action_release("arcane")
	if absf(b.x - last_x) < 3.0 and absf(b.y - last_y) < 40.0 and back_t <= 0.0:
		stuck_t += dt
		if stuck_t > 2.5:
			stuck_t = 0.0
			print("[bot] bloccato al tile %d (y=%.0f)" % [int(b.x / 64.0), b.y])
			Input.action_press("jump")
			jump_hold = 0.35
			back_t = 1.1
	else:
		stuck_t = 0.0
	last_x = b.x
	last_y = b.y
	if g.args.has("trace"):
		trace_t += dt
		if trace_t >= 0.15:
			trace_t = 0.0
			print("[trace] t=%.2f x=%.0f y=%.0f suolo=%s vy=%.0f hp=%d salti_aria=%d" % [t, b.x, b.y, str(b.on_ground), b.vy, p.hp, p.air_jumps])
	log_t += dt
	if log_t >= 10.0:
		log_t = 0.0
		print("[bot] t=%.0f tile=%d hp=%d mana=%d kills=%d score=%d morti=%d boss=%d fps=%d" % [t, int(b.x / 64.0), p.hp, int(p.mana), g.kills, g.score, deaths, g.boss_state, int(Performance.get_monitor(Performance.TIME_FPS))])

# Contro il boss: si avvicina guardandolo e spara senza sosta (con --god non può farsi male).
func _boss_fight(dt: float) -> void:
	var b := g.player.b
	var bd: float = g.boss.b.x - b.x
	var toward := "right" if bd > 0.0 else "left"
	var other := "left" if bd > 0.0 else "right"
	Input.action_release(other)
	if absf(bd) > 170.0:
		Input.action_press(toward)
	else:
		Input.action_release(toward)
	fire_t -= dt
	arc_t -= dt
	if fire_t <= 0.0:
		Input.action_press("fire")
		fire_t = 0.36
	elif fire_t < 0.24:
		Input.action_release("fire")
	if arc_t <= 0.0 and g.player.mana > 40.0:
		Input.action_press("arcane")
		arc_t = 2.2
	elif arc_t < 1.4:
		Input.action_release("arcane")
	log_t += dt
	if log_t >= 10.0:
		log_t = 0.0
		print("[bot] boss hp=%d/%d fase=%d mana=%d hp=%d" % [g.boss.hp, g.boss.max_hp, (g.boss as BossBase).phase, int(g.player.mana), g.player.hp])
