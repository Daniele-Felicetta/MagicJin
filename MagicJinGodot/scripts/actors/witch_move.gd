class_name WitchMove
extends RefCounted
# Movimento della strega: corsa con inversione decisa, salto (coyote time, buffer, altezza variabile, culmine lento),
# doppio salto, salto a muro con scivolata, Passo d'ombra (scatto invulnerabile) e caduta veloce.

static func step(w: Witch, dt: float) -> void:
	var b := w.b
	var g := w.g
	var inp := w.input_on
	w.dash_cd = maxf(0.0, w.dash_cd - dt)
	w.dash_inv = maxf(0.0, w.dash_inv - dt)
	w.wall_lock = maxf(0.0, w.wall_lock - dt)
	w.wall_coyote = maxf(0.0, w.wall_coyote - dt)
	w.skid_t = maxf(0.0, w.skid_t - dt)
	w.scrape_t = maxf(0.0, w.scrape_t - dt)
	var ax := Input.get_axis("left", "right") if inp else 0.0
	var dir := 0.0
	if absf(ax) > 0.35:
		dir = U.sgn(ax)
	var holding := inp and Input.is_action_pressed("jump")
	var jp := inp and Input.is_action_just_pressed("jump")
	var down := inp and Input.is_action_pressed("down")
	if w.slamming:                              # Schianto abissale: si cade a piombo, senza altri comandi
		Powers.tick_slam(w, dt)
		return
	if jp:
		w.jump_buf = Cfg.JUMP_BUFFER
	elif w.dash_t <= 0.0:
		w.jump_buf -= dt
	if b.on_ground:
		w.coyote = Cfg.COYOTE
		w.air_jumps = Powers.extra_jumps(g)
		w.air_dashes = 2 if g.has_boon("gale") else 1
	else:
		w.coyote -= dt
	var dash_want := inp and (Input.is_action_just_pressed("dash") or w.dash_buf > 0.0)
	if dash_want and down and not b.on_ground and w.kb_t <= 0.0 and Powers.has(g, "schianto"):
		w.dash_buf = 0.0
		Powers.start_slam(w)
		return
	# ---------- Passo d'ombra ----------
	if dash_want and w.dash_cd <= 0.0 and w.dash_t <= 0.0 and w.kb_t <= 0.0 and (b.on_ground or w.air_dashes > 0):
		_start_dash(w, dir)
	if w.dash_t > 0.0:
		_dash_tick(w, dt)
		var pvx := b.vx
		g.level.move_body(b, dt)
		if b.wall_dir != 0 and absf(pvx) > 1.0:
			w.dash_t = 0.0
			_end_dash(w, true)
		w.run_phase += absf(b.vx) * dt * 0.052
		return
	# ---------- corsa ----------
	var turning := false
	if w.kb_t <= 0.0:
		turning = dir != 0.0 and U.sgn(b.vx) == -dir and absf(b.vx) > 60.0
		var acc := 0.0
		if dir != 0.0:
			if b.on_ground:
				acc = Cfg.TURN_ACCEL if turning else Cfg.GROUND_ACCEL
			else:
				acc = Cfg.AIR_TURN if turning else Cfg.AIR_ACCEL
			if w.wall_lock > 0.0:
				acc *= 0.3
		else:
			acc = Cfg.GROUND_FRIC if b.on_ground else Cfg.AIR_ACCEL * 0.4
		b.vx = U.approach(b.vx, dir * Cfg.RUN_SPEED * w.speed_mul() * (0.55 if w.charging else 1.0), acc * dt)
		if dir != 0.0 and w.wall_lock <= 0.0:
			w.face = int(dir)
		if turning and b.on_ground and absf(b.vx) > 200.0 and w.skid_t <= 0.0:
			w.skid_t = 0.22
			w.dust(4)
	# ---------- contatto col muro ----------
	w.wall_slide = false
	if not b.on_ground and b.wall_dir != 0 and dir == float(b.wall_dir) and w.kb_t <= 0.0:
		w.wall_coyote = Cfg.WALL_COYOTE
		w.wall_side = b.wall_dir
		w.air_dashes = 2 if g.has_boon("gale") else 1
		if b.vy > 0.0:
			w.wall_slide = true
			w.face = b.wall_dir
	# ---------- salto ----------
	if jp and down and b.on_ground and g.level.on_thin_plat(b):
		b.drop_t = 0.22
		b.on_ground = false
		w.coyote = 0.0
		w.jump_buf = 0.0
		b.y += 4.0
	elif w.jump_buf > 0.0 and w.coyote > 0.0:
		b.vy = -Cfg.JUMP_V
		w.jump_buf = 0.0
		w.coyote = 0.0
		w.jumping = true
		b.on_ground = false
		w.squash = -0.22
		Sfx.play("jump")
		w.dust(6)
	elif w.jump_buf > 0.0 and w.wall_coyote > 0.0 and not b.on_ground:
		_wall_jump(w)
	elif jp and not b.on_ground and w.air_jumps > 0 and w.coyote <= 0.0:
		w.air_jumps -= 1
		b.vy = -Cfg.DJUMP_V
		w.jumping = true
		w.squash = -0.2
		Sfx.play("djump")
		Fx.I.burst(Vector2(b.x, b.y), 16, {"ang": PI / 2.0, "spread": PI * 1.3, "speed": [120.0, 360.0], "life": [0.25, 0.5], "size": [8.0, 18.0], "colors": [Color(0.85, 0.7, 1.0), Color(0.55, 0.3, 1.0), Color.WHITE], "drag": 3.0})
		Fx.I.pulse(Vector2(b.x, b.y), 150.0, 0.2, Color(0.63, 0.35, 1.0), 0.9, true)
	# ---------- gravita' ----------
	var grav := Cfg.GRAV_DOWN if b.vy > 0.0 else Cfg.GRAV_UP
	var max_fall := Cfg.MAX_FALL
	if b.vy >= 0.0:
		w.jumping = false
	if w.jumping and b.vy < 0.0 and not holding:
		grav *= Cfg.JUMP_CUT_MUL
	elif holding and not b.on_ground and absf(b.vy) < Cfg.APEX_VY:
		grav *= Cfg.APEX_MUL
	if down and not b.on_ground and b.vy > 0.0:
		grav *= 1.25
		max_fall = Cfg.FAST_FALL
	b.vy = minf(b.vy + grav * dt, max_fall)
	if w.wall_slide:
		b.vy = minf(b.vy, Cfg.WALL_SLIDE)
		_slide_fx(w, dt)
	elif holding and not down and not b.on_ground and b.vy > 230.0 and Powers.can_glide(g):
		b.vy = 230.0
		_glide_fx(w, dt)
	# ---------- movimento e atterraggio ----------
	var was_ground := b.on_ground
	var pvy := b.vy
	g.level.move_body(b, dt)
	if b.on_ground and not was_ground and pvy > 560.0:
		w.squash = minf(0.3, pvy / 6000.0)
		Sfx.play("land")
		w.dust(8)
	w.run_phase += absf(b.vx) * dt * 0.052
	if b.on_ground and absf(b.vx) > 240.0:
		w.step_t -= dt
		if w.step_t <= 0.0:
			w.step_t = 0.26
			Sfx.play("step", 0.5, 1.0, 0.12)
		if randf() < dt * 9.0:
			w.dust(1)

static func _wall_jump(w: Witch) -> void:
	var b := w.b
	var side := w.wall_side
	b.vx = -float(side) * Cfg.WALL_JUMP_VX
	b.vy = -Cfg.WALL_JUMP_VY
	w.face = -side
	w.wall_lock = 0.17
	w.wall_coyote = 0.0
	w.jump_buf = 0.0
	w.air_jumps = Powers.extra_jumps(w.g)
	w.jumping = true
	w.squash = -0.18
	Sfx.play("walljump")
	var p := Vector2(b.x + float(side) * 18.0, b.y - 60.0)
	Fx.I.burst(p, 10, {"ang": PI if side > 0 else 0.0, "spread": 1.4, "speed": [100.0, 360.0], "life": [0.2, 0.45], "size": [6.0, 14.0], "colors": [Color(0.85, 0.7, 1.0), Color(0.55, 0.3, 1.0), Color.WHITE]})
	Fx.I.pulse(p, 130.0, 0.18, Color(0.63, 0.35, 1.0), 0.9, true)

# planata: piume di cenere che restano indietro
static func _glide_fx(w: Witch, dt: float) -> void:
	w.glide_acc -= dt
	if w.glide_acc > 0.0:
		return
	w.glide_acc = 0.03
	var b := w.b
	for side in [-1.0, 1.0]:
		Fx.I.add_l.spawn(Vector2(b.x + side * randf_range(16.0, 40.0), b.y - randf_range(50.0, 80.0)), Vector2(side * randf_range(10.0, 60.0), randf_range(-90.0, -30.0)), randf_range(0.35, 0.7), randf_range(5.0, 11.0), 1.5, Color(1.2, 1.0, 2.2, 0.75), Color(0.5, 0.35, 1.0, 0.0), 0.0, 0.0, 0, false)

static func _slide_fx(w: Witch, dt: float) -> void:
	var b := w.b
	if w.scrape_t <= 0.0:
		w.scrape_t = 0.14
		Sfx.play("scrape", 0.35, 1.0, 0.1)
	if randf() < dt * 40.0:
		var p := Vector2(b.x + float(b.wall_dir) * 16.0, b.y - randf_range(10.0, 80.0))
		Fx.I.add_l.spawn(p, Vector2(-float(b.wall_dir) * randf_range(20.0, 90.0), randf_range(-30.0, 60.0)), randf_range(0.15, 0.35), randf_range(4.0, 8.0), 1.5, Color(1.4, 1.1, 2.2, 0.9), Color(0.5, 0.3, 1.0, 0.0), 0.0, 300.0, 0, false)

# ---------- Passo d'ombra ----------
static func _start_dash(w: Witch, dir: float) -> void:
	var b := w.b
	var d := dir if dir != 0.0 else float(w.face)
	w.dash_dir = d
	w.face = int(d)
	w.dash_t = Cfg.DASH_TIME
	w.dash_buf = 0.0
	w.dash_cd = Cfg.DASH_CD * (0.6 if w.g.has_boon("gale") else 1.0)
	w.dash_inv = Cfg.DASH_TIME + 0.07
	if w.g.has_boon("echo"):                    # dono: lo scatto lascia un'eco che esplode
		w.echo_t = 0.6
		w.echo_pos = Vector2(b.x, b.y - 54.0)
	w.dodge_done = false
	w.jumping = false
	if not b.on_ground:
		w.air_dashes -= 1
	b.vx = d * Cfg.DASH_SPEED * w.speed_mul()
	b.vy = 0.0
	w.trail_t = 0.0
	w.flame_acc = 0.0
	RunFx.bell(w.g, w)
	Sfx.play("dash")
	Fx.I.burst(Vector2(b.x, b.y - 50.0), 14, {"ang": PI if d > 0.0 else 0.0, "spread": 0.9, "speed": [200.0, 620.0], "life": [0.15, 0.35], "size": [6.0, 16.0], "colors": [Color(0.85, 0.7, 1.0), Color(0.55, 0.3, 1.0), Color.WHITE]})
	Fx.I.pulse(Vector2(b.x, b.y - 50.0), 170.0, 0.2, Color(0.63, 0.35, 1.0), 1.0, true)

static func _dash_tick(w: Witch, dt: float) -> void:
	var b := w.b
	w.dash_t -= dt
	b.vx = w.dash_dir * Cfg.DASH_SPEED * w.speed_mul()
	b.vy = 0.0
	if Powers.has(w.g, "scia"):
		w.flame_acc -= dt
		if w.flame_acc <= 0.0:
			w.flame_acc = 0.045
			Powers.dash_flame(w)
	w.trail_t -= dt
	if w.trail_t <= 0.0:
		w.trail_t = 0.022
		w.view.trail_push(w.position, w.face)
	if randf() < dt * 90.0:
		Fx.I.add_l.spawn(Vector2(b.x - w.dash_dir * 14.0, b.y - randf_range(10.0, 100.0)), Vector2(-w.dash_dir * randf_range(60.0, 240.0), randf_range(-40.0, 40.0)), randf_range(0.18, 0.4), randf_range(6.0, 12.0), 2.0, Color(1.2, 0.8, 2.2, 0.9), Color(0.5, 0.3, 1.0, 0.0), 0.0, 0.0, 0, false)
	if w.dash_t <= 0.0:
		_end_dash(w, false)

static func _end_dash(w: Witch, hit_wall: bool) -> void:
	var b := w.b
	if hit_wall:
		b.vx = 0.0
	else:
		b.vx = w.dash_dir * Cfg.RUN_SPEED * 1.12
	b.vy = minf(b.vy, 0.0)
