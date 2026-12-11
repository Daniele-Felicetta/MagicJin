class_name Witch
extends Node2D
# La strega spettrale: fisica del personaggio, magie (fuoco e energia viola), danni e morte.

var g: Game
var b := Body.new(Cfg.PLAYER_W, Cfg.PLAYER_H)
var view: WitchView
var body_light: PointLight2D
var orb_light: PointLight2D

var face := 1
var max_hp := Cfg.MAX_HP
var hp := Cfg.MAX_HP
var max_mana := Cfg.MAX_MANA
var mana := Cfg.MAX_MANA
var shroud_on := false     # dono "Sudario": il velo e' pronto a parare un colpo
var shroud_cd := 0.0
var echo_t := 0.0          # dono "Eco d'ombra": tempo all'esplosione dell'eco lasciata dallo scatto
var echo_pos := Vector2.ZERO
var dead := false
var dead_t := 0.0
var inv := 0.0
var kb_t := 0.0
var hurt_t := 0.0
var coyote := 0.0
var jump_buf := 0.0
var dash_buf := 0.0        # scatto premuto durante un fermo immagine: resta in attesa per un istante
var raise_buf := 0.0       # risveglio premuto durante un fermo immagine: idem
var air_jumps := 1
var cd_fire := 0.0
var cd_arcane := 0.0
var cd_soul := 0.0
var cd_raise := 0.0
var dash_cd := 0.0
var dash_t := 0.0
var dash_dir := 1.0
var dash_inv := 0.0        # invulnerabilita' del Passo d'ombra (un poco piu' lunga dello scatto)
var air_dashes := 1
var dodge_done := false
var trail_t := 0.0
var wall_lock := 0.0       # dopo un salto a muro il controllo orizzontale e' ridotto per un attimo
var wall_coyote := 0.0
var wall_side := 0
var wall_slide := false
var scrape_t := 0.0
var skid_t := 0.0
var jumping := false       # salto in corso: se si lascia SPAZIO la salita si accorcia
var mouse_block := false  # dopo un clic nel menu il mouse non lancia magie finche' non viene rilasciato
var charging := false
var charge := 0.0
var charge_mouse := false
var cast_t := 0.0
var aim := Vector2.RIGHT
var last_spell := "fire"
var no_mana_t := 0.0
var t := 0.0
var run_phase := 0.0
var squash := 0.0
var safe := Vector2.ZERO
var safe_t := 0.0
var step_t := 0.0
var input_on := true      # false nella schermata del titolo
# --- discesa ---
var cd_arcano := 0.0       # ricarica dell'arcano
var arcano_buf := 0.0
var slamming := false      # Schianto abissale in corso
var spectre_t := 0.0       # Forma spettrale
var cloak_cd := 0.0        # mantello di nebbia
var dash_count := 0        # campana dei morti
var flame_acc := 0.0       # scia ardente
var glide_acc := 0.0

func setup(game: Game) -> void:
	g = game
	view = WitchView.new()
	add_child(view)
	view.build(self)
	body_light = PointLight2D.new()
	body_light.texture = U.light_tex()
	body_light.color = Color(0.7, 0.66, 1.0)
	body_light.energy = 0.62
	body_light.texture_scale = 4.4
	body_light.height = 150.0
	body_light.position = Vector2(0, -56)
	body_light.shadow_enabled = true
	body_light.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	body_light.shadow_filter_smooth = 3.0
	add_child(body_light)
	orb_light = PointLight2D.new()
	orb_light.texture = U.light_tex()
	orb_light.height = 150.0
	orb_light.texture_scale = 2.6
	orb_light.energy = 1.0
	add_child(orb_light)

func spawn(feet: Vector2) -> void:
	b.x = feet.x
	b.y = feet.y
	b.vx = 0.0
	b.vy = 0.0
	face = 1
	update_limits()
	hp = max_hp
	mana = max_mana
	shroud_on = g.has_boon("shroud")
	shroud_cd = 0.0
	echo_t = 0.0
	dead = false
	dead_t = 0.0
	inv = 1.0
	kb_t = 0.0
	hurt_t = 0.0
	coyote = 0.0
	jump_buf = 0.0
	dash_buf = 0.0
	raise_buf = 0.0
	air_jumps = 1
	cd_fire = 0.0
	cd_arcane = 0.0
	cd_soul = 0.0
	cd_raise = 0.0
	dash_cd = 0.0
	dash_t = 0.0
	dash_inv = 0.0
	air_dashes = 1
	wall_lock = 0.0
	wall_coyote = 0.0
	wall_slide = false
	skid_t = 0.0
	jumping = false
	view.trail.clear()
	charging = false
	charge = 0.0
	cast_t = 0.0
	aim = Vector2.RIGHT
	last_spell = "fire"
	squash = 0.0
	cd_arcano = 0.0
	arcano_buf = 0.0
	slamming = false
	spectre_t = 0.0
	cloak_cd = 0.0
	safe = feet
	safe_t = 0.0
	position = feet
	view.modulate = Color.WHITE
	view.scale = Vector2.ONE
	view.snap()
	reset_physics_interpolation()

# cuori e mana massimi: doni e, nella discesa, reliquie e Santuario
func update_limits() -> void:
	max_hp = Cfg.MAX_HP + (2 if g.has_boon("heart") else 0)
	max_mana = Cfg.MAX_MANA
	if g.run != null:
		max_hp = maxi(1, max_hp + g.run.hp_bonus())
		max_mana = g.run.max_mana()
	hp = mini(hp, max_hp)
	mana = minf(mana, max_mana)

func regen_mul() -> float:
	return Settings.mana_mul() * (g.run.regen_mul() if g.run != null else 1.0)

func chest() -> Vector2:
	return Vector2(b.x, b.y - 80.0)

func mid() -> Vector2:
	return Vector2(b.x, b.y - b.h * 0.5)

func hand() -> Vector2:
	return chest() + aim * 118.0

# ---------- mira ----------
func aim_vec(via_mouse: bool) -> Vector2:
	var s := chest()
	if via_mouse:
		var d := g.mouse_world() - s
		if d.length() < 1.0:
			d = Vector2(face, 0)
		face = 1 if d.x >= 0.0 else -1
		return d.normalized()
	var best := Vector2.ZERO
	var bd := 1e9
	var found := false
	for e in g.enemies:
		if e.dead or e.untargetable:
			continue
		var ep: Vector2 = e.mid()
		var d: Vector2 = ep - s
		var dist := d.length()
		if U.sgn(d.x) != float(face) or dist > 1120.0 or dist < 24.0:
			continue
		if atan2(absf(d.y), absf(d.x)) > 0.8 or g.level.ray(s.x, s.y, ep.x, ep.y):
			continue
		if dist < bd:
			bd = dist
			best = d / dist
			found = true
	return best if found else Vector2(face, 0)

func spells(dt: float) -> void:
	if mouse_block and not Inp.mouse_event_active():
		mouse_block = false
	var fk := input_on and Input.is_action_pressed("fire")
	var fm := input_on and not mouse_block and Input.is_action_pressed("fire_m")
	var ak := input_on and Input.is_action_pressed("arcane")
	var am := input_on and not mouse_block and Input.is_action_pressed("arcane_m")
	var arc_want := ak or am
	var sk := input_on and Input.is_action_pressed("soul")
	var sm := input_on and not mouse_block and Input.is_action_pressed("soul_m")
	no_mana_t -= dt
	if (sk or sm) and cd_soul <= 0.0 and not charging:
		if mana >= soul_cost():
			aim = aim_vec(not sk)
			mana -= soul_cost()
			cd_soul = Cfg.SOUL_CD
			cast_t = 0.3
			last_spell = "soul"
			Spells.cast_soul(g, self, aim)
		elif no_mana_t <= 0.0:
			no_mana_t = 0.7
			g.hud_note("Anima esaurita")
	if input_on and g.run != null:
		_arcano_input()
	var raise_want := input_on and (Inp.pressed("raise") or raise_buf > 0.0)
	var it := g.focus_interact
	if it != null and (raise_want or (input_on and Inp.pressed("use"))):
		raise_buf = 0.0
		raise_want = false
		it.use()
	if raise_want and cd_raise <= 0.0 and not charging:
		raise_buf = 0.0
		var rr := Minions.nearest_remains(g, self)
		if rr == null:
			cd_raise = 0.35
			g.hud_note("Nessun resto vicino da risvegliare")
		elif mana >= Cfg.RAISE_MANA:
			aim = (rr.position + Vector2(0.0, -30.0) - chest()).normalized()
			mana -= Cfg.RAISE_MANA
			cd_raise = Cfg.RAISE_CD
			cast_t = 0.4
			last_spell = "soul"
			Minions.cast(g, self)
		elif no_mana_t <= 0.0:
			no_mana_t = 0.7
			g.hud_note("Anima esaurita")
	if (fk or fm) and cd_fire <= 0.0 and not charging:
		if mana >= Cfg.FIRE_MANA:
			aim = aim_vec(not fk)
			mana -= Cfg.FIRE_MANA
			cd_fire = Cfg.FIRE_CD
			cast_t = 0.22
			last_spell = "fire"
			Spells.cast_fire(g, self, aim)
		elif no_mana_t <= 0.0:
			no_mana_t = 0.7
			g.hud_note("Anima esaurita")
	if not charging:
		if arc_want and cd_arcane <= 0.0:
			if mana >= Cfg.ARCANE_MANA:
				charging = true
				charge = 0.0
				charge_mouse = not ak
				mana -= Cfg.ARCANE_MANA
				last_spell = "arcane"
				Sfx.play("charge")
			elif no_mana_t <= 0.0:
				no_mana_t = 0.7
				g.hud_note("Anima esaurita")
	else:
		aim = aim_vec(charge_mouse)
		if arc_want:
			if charge < 1.0 and mana > 0.0:
				var voice := g.has_boon("voice")
				charge = minf(1.0, charge + dt / (Cfg.ARCANE_CHARGE_TIME * (0.5 if voice else 1.0)))
				mana = maxf(0.0, mana - Cfg.ARCANE_DRAIN * (0.6 if voice else 1.0) * dt)
			if randf() < dt * 55.0:
				var a := randf() * TAU
				var r := 70.0 + charge * 40.0
				var org := hand()
				Fx.I.add_l.spawn(org + Vector2.from_angle(a) * r, -Vector2.from_angle(a) * r * 4.5, 0.22, 10.0, 3.0, Color(1.3, 0.8, 2.0, 1.0), Color(0.6, 0.3, 1.2, 0.0), 0.0, 0.0, 0, false)
		else:
			Spells.cast_arcane(g, self, aim, 0.0 if charge < 0.18 else charge)
			charging = false
			charge = 0.0
			cd_arcane = Cfg.ARCANE_CD
			cast_t = 0.25
	if not charging:
		mana = minf(max_mana, mana + Cfg.MANA_REGEN * regen_mul() * dt)

# arcano (Q): serve la discesa e un grimorio
func _arcano_input() -> void:
	if not (Inp.pressed("arcano") or arcano_buf > 0.0) or charging:
		return
	arcano_buf = 0.0
	if g.run.arcano == "":
		g.hud_note("Non hai ancora un arcano: cerca un grimorio")
	elif cd_arcano > 0.0:
		g.hud_note("L'arcano si sta ricaricando (%d s)" % ceili(cd_arcano))
	else:
		aim = aim_vec(Input.is_mouse_button_pressed(MOUSE_BUTTON_XBUTTON1))
		Arcana.cast(g, self)

# velocita' di corsa: stivali e forma spettrale
func speed_mul() -> float:
	var m := 1.25 if spectre_t > 0.0 else 1.0
	return m * (g.run.speed_mul() if g.run != null else 1.0)

# la fenice la riporta in piedi dov'e' caduta (o all'ultimo punto sicuro)
func revive() -> void:
	dead = false
	dead_t = 0.0
	hp = maxi(2, int(max_hp * 0.5))
	mana = max_mana
	inv = 3.0
	b.x = safe.x
	b.y = safe.y - 1.0
	b.vx = 0.0
	b.vy = 0.0
	position = Vector2(b.x, b.y)
	reset_physics_interpolation()
	view.modulate = Color.WHITE
	view.scale = Vector2.ONE
	view.snap()
	body_light.energy = 0.62
	Sfx.play("relic")
	Sfx.play("boon")
	Fx.I.flash(Color(1.0, 0.6, 0.25), 0.7)
	Fx.I.pulse(mid(), 800.0, 1.2, Color(1.0, 0.6, 0.2), 2.6, true)
	Fx.I.burst(mid(), 60, {"speed": [150.0, 700.0], "life": [0.6, 1.5], "size": [8.0, 18.0], "colors": [Color(1.0, 0.85, 0.45), Color(1.0, 0.5, 0.15)], "grav": -200.0, "drag": 1.4})
	g.banner("La fenice ti rialza", 3.0)
	Boons.hit_area(g, mid(), 320.0, 6, 2.5, true)

# ---------- ciclo ----------
func tick(dt: float) -> void:
	t += dt
	if dead:
		dead_t += dt
		var k := clampf(dead_t / 1.3, 0.0, 1.0)
		view.modulate = Color(1, 1, 1, 1.0 - k)
		view.scale = Vector2(1.0 + k * 0.25, 1.0 - k * 0.5)
		view.update_view(dt, g.wind_at(position))
		orb_light.energy = maxf(0.0, 1.0 - k * 2.0)
		body_light.energy = 0.8 * (1.0 - k)
		return
	inv = maxf(0.0, inv - dt)
	kb_t = maxf(0.0, kb_t - dt)
	hurt_t = maxf(0.0, hurt_t - dt)
	cast_t = maxf(0.0, cast_t - dt)
	b.drop_t = maxf(0.0, b.drop_t - dt)
	squash *= maxf(0.0, 1.0 - dt * 14.0)
	cd_fire = maxf(0.0, cd_fire - dt)
	cd_arcane = maxf(0.0, cd_arcane - dt)
	cd_soul = maxf(0.0, cd_soul - dt)
	cd_raise = maxf(0.0, cd_raise - dt)
	dash_buf = maxf(0.0, dash_buf - dt)
	raise_buf = maxf(0.0, raise_buf - dt)
	arcano_buf = maxf(0.0, arcano_buf - dt)
	cd_arcano = maxf(0.0, cd_arcano - dt)
	cloak_cd = maxf(0.0, cloak_cd - dt)
	WitchMove.step(self, dt)
	Boons.tick_player(self, dt)
	spells(dt)
	if charging or cast_t > 0.0:
		face = 1 if aim.x >= 0.0 else -1
	# ultimo punto sicuro (per risalire dopo una caduta)
	if b.on_ground and g.level.edges_solid(b):
		safe_t += dt
		if safe_t > 0.4:
			safe = Vector2(b.x, b.y)
	else:
		safe_t = 0.0
	if inv <= 0.0 and dash_inv <= 0.0 and g.level.spike_hit(b):
		if hurt(1, b.x):
			b.vy = -920.0
	if b.y > g.level.void_y:
		fall()
	position = Vector2(b.x, b.y)
	# aura spettrale
	if randf() < dt * 16.0:
		Fx.I.add_l.spawn(Vector2(b.x + randf_range(-20, 20), b.y - randf_range(20, 90)), Vector2(randf_range(-20, 20), randf_range(-90, -30)), randf_range(0.6, 1.1), randf_range(6.0, 12.0), 2.0, Color(0.8, 0.5, 2.0, 0.8), Color(0.5, 0.3, 1.5, 0.0), 0.0, 0.0, 0, false)
	view.update_view(dt, g.wind_at(position))
	# luci
	orb_light.position = view.orb_pos()
	var col := view.spell_col
	orb_light.color = col
	var fl := 0.88 + 0.12 * sin(t * 19.0) + 0.05 * sin(t * 43.0)
	orb_light.energy = (0.9 + charge * 1.6 + (0.9 if cast_t > 0.0 else 0.0)) * fl
	orb_light.texture_scale = 2.6 + charge * 2.8
	var al := 1.0
	if dash_inv > 0.0:
		al = 0.5
	elif inv > 0.0 and int(t * 24.0) % 2 == 1:
		al = 0.38
	view.modulate = Color(0.55, 1.35, 1.1, 0.5) if spectre_t > 0.0 else Color(1, 1, 1, al)

# Durante un fermo immagine (colpo, uccisione) il gioco non legge i tasti: il salto, lo scatto e il risveglio premuti in
# quell'attimo si tengono da parte per il tempo del buffer, cosi' la ripresa li esegue invece di perderli.
func latch_presses() -> void:
	if not input_on:
		return
	if Input.is_action_just_pressed("jump"):
		jump_buf = Cfg.JUMP_BUFFER
	if Input.is_action_just_pressed("dash"):
		dash_buf = Cfg.JUMP_BUFFER
	if Input.is_action_just_pressed("raise") or Input.is_action_just_pressed("use"):
		raise_buf = Cfg.JUMP_BUFFER
	if Input.is_action_just_pressed("arcano"):
		arcano_buf = Cfg.JUMP_BUFFER

func dust(n: int) -> void:
	Fx.I.burst(Vector2(b.x, b.y - 2.0), n, {"ang": -PI / 2.0, "spread": PI * 0.9, "speed": [60.0, 180.0], "life": [0.25, 0.5], "size": [10.0, 22.0], "colors": [Color(0.55, 0.52, 0.62, 0.5), Color(0.38, 0.35, 0.45, 0.5)], "add": false, "grav": 120.0, "end": 1.6})

# schivata perfetta: un attacco ti ha mancata mentre eri nel Passo d'ombra
func _dodged() -> void:
	if dodge_done:
		return
	dodge_done = true
	g.dodges += 1
	add_mana(22.0)
	g.slow_t = maxf(g.slow_t, 0.45)
	g.hud_note("Schivata perfetta")
	Sfx.play("dodge")
	Fx.I.pulse(mid(), 260.0, 0.35, Color(0.75, 0.55, 1.0), 1.3, true)
	Fx.I.burst(mid(), 18, {"speed": [120.0, 480.0], "life": [0.3, 0.7], "size": [6.0, 14.0], "colors": [Color(0.9, 0.8, 1.0), Color(0.6, 0.4, 1.0), Color.WHITE], "drag": 2.0})

func hurt(n: int, from_x: float) -> bool:
	if dead:
		return false
	if dash_inv > 0.0 and inv <= 0.0:
		_dodged()
		return false
	if inv > 0.0 or g.args.has("god"):       # --god: invulnerabile (solo per le prove)
		return false
	if RunFx.cloak(g, self):
		return false
	if Boons.shroud_absorb(self):
		return true
	g.combo_break()
	hp -= n
	inv = Cfg.HURT_INVULN
	hurt_t = 0.3
	var d := U.sgn(b.x - from_x)
	if d == 0.0:
		d = -float(face)
	b.vx = d * 600.0
	b.vy = -680.0
	kb_t = 0.22
	b.on_ground = false
	charging = false
	charge = 0.0
	slamming = false
	Sfx.play("hurt")
	Fx.I.shake(12.0, 0.25)
	Fx.I.freeze(0.06)
	Fx.I.flash(Color(1.0, 0.1, 0.2), 0.35)
	Fx.I.burst(mid(), 12, {"speed": [120.0, 480.0], "life": [0.2, 0.5], "size": [6.0, 14.0], "colors": [Color(1.0, 0.35, 0.5), Color(0.85, 0.7, 1.0)]})
	g.damage_flash = 1.0
	if hp <= 0:
		die()
	else:
		RunFx.on_hurt(g, self)
	return true

func fall() -> void:
	hp -= 1
	Sfx.play("hurt")
	Fx.I.shake(12.0, 0.3)
	Fx.I.flash(Color(1.0, 0.1, 0.2), 0.3)
	var old := position
	b.x = safe.x
	b.y = safe.y - 1.0
	b.vx = 0.0
	b.vy = 0.0
	inv = 1.6
	position = Vector2(b.x, b.y)
	reset_physics_interpolation()
	view.teleported(position - old)
	Fx.I.burst(mid(), 18, {"speed": [120.0, 480.0], "life": [0.3, 0.7], "size": [8.0, 16.0], "colors": [Color(0.85, 0.7, 1.0), Color(0.55, 0.3, 1.0)]})
	if hp <= 0:
		die()

func die() -> void:
	if dead:
		return
	dead = true
	hp = 0
	charging = false
	slamming = false
	spectre_t = 0.0
	dead_t = 0.0
	Sfx.play("die")
	Fx.I.shake(20.0, 0.5)
	Fx.I.freeze(0.12)
	Fx.I.burst(mid(), 46, {"speed": [80.0, 680.0], "life": [0.5, 1.4], "size": [6.0, 16.0], "colors": [Color(0.85, 0.7, 1.0), Color(0.55, 0.3, 1.0), Color(0.72, 0.4, 1.0), Color.WHITE], "drag": 1.5, "grav": -120.0})
	Fx.I.pulse(mid(), 420.0, 0.7, Color(0.63, 0.35, 1.0), 1.5, true)

func heal(n: int) -> void:
	hp = mini(max_hp, hp + n)

func soul_cost() -> float:
	return Cfg.SOUL_MANA * (0.7 if g.has_boon("wisps") else 1.0)

func add_mana(n: float) -> void:
	mana = minf(max_mana, mana + n)

func rect() -> Rect2:
	return b.rect()
