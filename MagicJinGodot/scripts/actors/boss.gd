class_name Boss
extends BossBase
# Il Re delle Ossa: schianto con onde d'urto, teschi guidati, evocazione, carica. Seconda fase sotto metà vita;
# in fondo alla discesa una terza fase (punte dal pavimento e pioggia di teschi, vedi KingRage).

var phase2 := false
var last_atk := ""
var clip_mat: ShaderMaterial
var rage: KingRage

func setup(game: Game, feet: Vector2) -> void:
	kind = "king"
	boss_init(game, feet, 104.0, 216.0, 150.0 if game.run == null else 200.0)
	title = "RE DELLE OSSA"
	chase_speed = 224.0
	if g.run != null:
		rage = KingRage.new(self)
	rise = 1.6
	rise_max = 1.6
	go("walk", 0.0)
	view = SkelView.new()
	clip_mat = ShaderMaterial.new()
	clip_mat.shader = load("res://shaders/clip_y.gdshader")
	clip_mat.set_shader_parameter("clip_y", b.y + 4.0)
	view.material = clip_mat
	add_child(view)
	view.build(self, "king", 1.9)
	fire_light.texture_scale = 5.0
	Sfx.play("roar")
	Fx.I.shake(24.0, 1.4)

func pose_state() -> String:
	match state:
		"slam_wind", "charge_wind":
			return "windup"
		"slam_hit":
			return "attack"
		"skull_wind", "summon_wind", "roar":
			return "windup2"
		"stunned":
			return "stun"
		"charge":
			return "chase"
		"walk":
			return "chase" if absf(b.vx) > 8.0 else "idle"
	return "idle"

func hurt(dmg: int, o: Dictionary = {}) -> String:
	if state == "stunned":
		dmg = ceili(dmg * 1.4)
	return super.hurt(dmg, o)

func tick(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt)
	if rise > 0.0:
		rise -= dt
		clip_mat.set_shader_parameter("clip_y", b.y + 4.0 if rise > 0.0 else 1.0e9)
		view.position.y = clampf(rise / rise_max, 0.0, 1.0) * 230.0
		if randf() < dt * 60.0:
			Fx.I.burst(Vector2(b.x + randf_range(-56, 56), b.y), 1, {"ang": -PI / 2.0, "spread": 1.2, "speed": [80.0, 320.0], "life": [0.3, 0.8], "size": [10.0, 26.0], "colors": [Color(0.55, 0.5, 0.7, 0.6), Color(0.3, 0.9, 0.5, 0.5)], "add": false, "grav": 560.0})
		view.tick_view(dt)
		return
	view.position.y = 0.0
	clip_mat.set_shader_parameter("clip_y", 1.0e9)
	tick_burn(dt)
	if dead:
		return
	var p := g.player
	var dx := p.b.x - b.x
	var adx := absf(dx)
	if enter_phase(2, 0.5, "Il Re si infuria!"):
		phase2 = true
		go("roar", 1.1)
	if rage != null and enter_phase(3, 0.25, "La corona si spezza!"):
		go("roar", 1.4)
		rage.start()
	state_t -= dt
	atk_cd -= dt
	if g.args.has("noai"):
		b.vx = 0.0
	else:
		_think(dt, p, dx, adx)
		if rage != null:
			rage.tick(dt)
	b.vy = minf(b.vy + 3920.0 * dt, 1680.0)
	g.level.move_body(b, dt)
	position = Vector2(b.x, b.y)
	if state != "stunned":
		contact(2 if state == "charge" else 1)
	view.tick_view(dt)

func _think(dt: float, p: Witch, dx: float, adx: float) -> void:
	match state:
		"walk":
			face = 1 if dx > 0.0 else -1
			b.vx = face * (224.0 if phase2 else 160.0) if adx > 128.0 else 0.0
			if atk_cd <= 0.0 and not p.dead:
				_next_attack(adx)
		"roar":
			b.vx = 0.0
			if state_t <= 0.0:
				go("walk", 0.0)
		"slam_wind":
			b.vx = 0.0
			if state_t <= 0.0:
				go("slam_hit", 0.12)
		"slam_hit":
			b.vx = 0.0
			if state_t <= 0.0:
				_slam()
				_rest("slam")
		"skull_wind":
			b.vx = 0.0
			face = 1 if dx > 0.0 else -1
			if state_t <= 0.0:
				_skulls()
				_rest("skulls")
		"summon_wind":
			b.vx = 0.0
			if state_t <= 0.0:
				_summon()
				_rest("summon")
		"charge_wind":
			b.vx = 0.0
			if state_t <= 0.0:
				go("charge", 1.1)
				b.vx = face * 1000.0
				Sfx.play("roar")
		"charge":
			b.vx = face * 1000.0
			if randf() < dt * 50.0:
				Fx.I.burst(Vector2(b.x - face * 48.0, b.y), 1, {"speed": [40.0, 200.0], "life": [0.2, 0.5], "size": [10.0, 24.0], "colors": [Color(0.55, 0.5, 0.7, 0.6), Color(0.3, 0.9, 0.5, 0.5)], "grav": -80.0, "add": false})
			if b.wall_dir != 0:
				b.vx = 0.0
				Sfx.play("slam")
				Fx.I.shake(24.0, 0.5)
				Fx.I.burst(Vector2(b.x + face * 56.0, mid().y), 22, {"speed": [120.0, 480.0], "life": [0.3, 0.8], "size": [8.0, 20.0], "colors": [Color(0.55, 0.5, 0.7), Color(0.36, 0.33, 0.5)], "add": false, "grav": 800.0, "coll": true})
				go("stunned", 1.6)
			elif state_t <= 0.0:
				_rest("charge")
		"stunned":
			b.vx = 0.0
			if state_t <= 0.0:
				_rest("stun")
		"recover":
			b.vx = 0.0
			if state_t <= 0.0:
				go("walk", 0.0)

func _rest(what: String) -> void:
	last_atk = what
	atk_cd = randf_range(0.3, 0.8) if phase2 else randf_range(0.8, 1.4)
	go("recover", 0.8 if what == "slam" else 0.55)

func _next_attack(adx: float) -> void:
	var cycle: Array = ["slam", "charge", "skulls", "slam", "summon", "charge"] if phase2 else ["slam", "skulls", "slam", "summon"]
	var a: String = cycle[pattern % cycle.size()]
	pattern += 1
	if adx < 152.0:
		a = "slam"
	if a == "summon" and summoned_alive() >= 3:
		a = "skulls"
	match a:
		"slam":
			go("slam_wind", 0.6 if phase2 else 0.85)
		"skulls":
			go("skull_wind", 0.85)
		"summon":
			go("summon_wind", 1.1)
			Sfx.play("summon")
		_:
			go("charge_wind", 0.65)

func _slam() -> void:
	var fx := b.x
	var fy := b.y
	Sfx.play("slam")
	Fx.I.shake(26.0, 0.5)
	Fx.I.flash(Color.WHITE, 0.18)
	Fx.I.pulse(Vector2(fx + face * 90.0, fy - 10.0), 440.0, 0.4, Color(0.24, 0.86, 0.5), 1.6, true)
	var hb := Rect2(b.right() - 16.0 if face > 0 else b.left() - 120.0, b.y - b.h + 24.0, 136.0, b.h - 24.0)
	if hb.intersects(g.player.rect()):
		g.player.hurt(2, fx)
	for d in [-1.0, 1.0]:
		var pr := Proj.new()
		pr.setup(g, "wave", false, Vector2(fx + d * 64.0, fy - 28.0), Vector2(d * (760.0 if phase2 else 600.0), 0.0), 28.0, 1, 2.4)
		g.add_proj(pr)
	Fx.I.burst(Vector2(fx + face * 90.0, fy), 26, {"ang": -PI / 2.0, "spread": 2.6, "speed": [160.0, 640.0], "life": [0.3, 0.9], "size": [8.0, 24.0], "colors": [Color(0.55, 0.5, 0.7), Color(0.36, 0.33, 0.5), Color(0.49, 1.0, 0.6)], "add": false, "grav": 1500.0, "coll": true})

func _skulls() -> void:
	var p := g.player
	var sx := b.x + face * 24.0
	var sy := b.y - b.h + 8.0
	var n := 5 if phase2 else 3
	var base := (p.mid() - Vector2(sx, sy)).angle()
	for i in n:
		var a := base + (float(i) - float(n - 1) / 2.0) * 0.34
		var pr := Proj.new()
		pr.setup(g, "skull", false, Vector2(sx, sy), Vector2.from_angle(a) * 380.0, 20.0, 1, 5.0, {"shootable": true})
		g.add_proj(pr)
	Sfx.play("summon")
	Fx.I.pulse(Vector2(sx, sy), 240.0, 0.3, Color(0.24, 0.86, 0.5), 1.2)

func _summon() -> void:
	var n := mini(2, 4 - summoned_alive())
	for i in n:
		var x := clamp_x(b.x + (1.0 if i == 1 else -1.0) * randf_range(240.0, 480.0), 40.0)
		var kd := "shield" if phase2 and i == 1 else "warrior"
		summon(kd, Vector2(floorf(x / 64.0) * 64.0 + 32.0, floor_y()))
	Sfx.play("summon")
	Fx.I.shake(8.0, 0.3)
