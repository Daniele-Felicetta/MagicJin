class_name Colossus
extends Enemy
# Il Custode del Mausoleo: un gigante di ossa con uno scudo enorme. Le fiammate rimbalzano sullo scudo davanti
# (si vince girandogli attorno, con l'energia viola, le anime erranti o i servi). Schianta il suolo e spazza davanti a se'.

const SIGHT := 960.0

var atk_cd := 1.2
var hit_done := false
var hit_m := false
var turn_t := 0.0
var announced := false
var step_t := 0.0
var clip_mat: ShaderMaterial

func setup(game: Game, feet: Vector2) -> void:
	kind = "colossus"
	init_enemy(game, feet, 84.0, 190.0)
	hp = maxi(1, roundi(44.0 * Settings.enemy_hp_mul()))
	max_hp = hp
	score_v = 1200
	chase_speed = 120.0
	loot_mana = 1.0
	loot_hp = 1.0
	kb_mul = 0.15
	stun_mul = 0.3
	burn_mul = 0.4
	face = -1
	atk_cd = 1.2
	go("idle", 1.0)
	view = SkelView.new()
	clip_mat = ShaderMaterial.new()
	clip_mat.shader = load("res://shaders/clip_y.gdshader")
	clip_mat.set_shader_parameter("clip_y", 1.0e9)
	view.material = clip_mat
	add_child(view)
	view.build(self, "shield", 1.7)
	view.eye_col = Color(1.0, 0.28, 0.2)
	view.rag_col = Color(0.14, 0.1, 0.22)
	fire_light.texture_scale = 3.6
	g.guardian = self

func pose_state() -> String:
	match state:
		"slam_wind", "swing_wind":
			return "windup"
		"slam", "swing":
			return "attack"
		"recover":
			return "idle"
	return state

func ground_ahead(d: float) -> bool:
	var x := (b.right() + 14.0) if d > 0.0 else (b.left() - 14.0)
	return g.level.ground_at(floori(x / 64.0), floori((b.y + 8.0) / 64.0))

func wall_ahead(d: float) -> bool:
	var x := (b.right() + 8.0) if d > 0.0 else (b.left() - 8.0)
	var tx := floori(x / 64.0)
	return g.level.solid_at(tx, floori((b.y - 16.0) / 64.0)) or g.level.solid_at(tx, floori((b.y - b.h + 8.0) / 64.0))

func blocked(d: float) -> bool:
	return wall_ahead(d) or not ground_ahead(d)

# lo scudo para tutto cio' che arriva da davanti e non trapassa
func hurt(dmg: int, o: Dictionary = {}) -> String:
	if dead:
		return "ignored"
	if not o.has("pierce") and not o.has("dot") and not o.has("spirit") and o.has("from_x") and (float(o["from_x"]) - b.x) * float(face) > 0.0:
		Sfx.play("clang")
		flash_shield = 0.12
		Fx.I.burst(Vector2(b.x + face * 80.0, mid().y - 14.0), 10, {"speed": [120.0, 480.0], "life": [0.1, 0.3], "size": [4.0, 9.0], "colors": [Color.WHITE, Color(1.0, 0.88, 0.54), Color(0.62, 0.71, 1.0)], "kind": 1, "energy": 2.0})
		return "block"
	return super.hurt(dmg, o)

func die(o: Dictionary = {}) -> void:
	super.die(o)
	var m := mid()
	g.debris.skeleton_burst(m, 0.0, true)
	g.drop(m, true, false)
	Fx.I.shake(18.0, 0.5)
	Fx.I.freeze(0.08)
	Fx.I.pulse(m, 460.0, 0.6, Color(0.9, 0.7, 0.4), 1.6, true)
	g.banner("Il Custode è caduto", 2.4)

func tick(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt)
	flash_shield = maxf(0.0, flash_shield - dt)
	tick_burn(dt)
	if dead:
		return
	if stun > 0.0:
		stun -= dt
	else:
		think(dt)
	b.vy = minf(b.vy + 3920.0 * dt, 1680.0)
	if stun > 0.0:
		b.vx = U.approach(b.vx, 0.0, 2000.0 * dt)
	g.level.move_body(b, dt)
	position = Vector2(b.x, b.y)
	if b.y > g.level.world_h + 200.0:
		dead = true
	if absf(b.vx) > 30.0 and b.on_ground:             # ogni passo fa tremare il pavimento
		step_t -= dt
		if step_t <= 0.0:
			step_t = 0.6
			if absf(g.player.b.x - b.x) < 1100.0:
				Sfx.play("stomp", 0.45)
				Fx.I.shake(3.5, 0.1)
				Fx.I.burst(Vector2(b.x + face * 20.0, b.y), 4, {"ang": -PI / 2.0, "spread": 1.6, "speed": [40.0, 160.0], "life": [0.3, 0.6], "size": [8.0, 18.0], "colors": [Color(0.4, 0.36, 0.45, 0.5)], "add": false, "grav": 200.0})
	view.tick_view(dt)

func _spot(dx: float) -> void:
	face = 1 if dx > 0.0 else -1
	go("chase", 0.0)
	Sfx.play("spot", 0.7, 0.6)
	if not announced:
		announced = true
		g.banner("Il Custode del Mausoleo", 2.8)
		Sfx.play("roar", 0.5, 1.3)
		Fx.I.shake(10.0, 0.5)

func think(dt: float) -> void:
	if g.args.has("noai"):
		b.vx = 0.0
		return
	var p := g.player
	var dx := p.b.x - b.x
	var dy := p.mid().y - mid().y
	var adx := absf(dx)
	var see := not p.dead and adx < SIGHT and absf(dy) < 360.0
	state_t -= dt
	atk_cd -= dt
	match state:
		"idle":
			b.vx = 0.0
			if see:
				_spot(dx)
			elif state_t <= 0.0:
				go("patrol", randf_range(2.0, 4.0))
		"patrol":
			b.vx = face * 55.0
			if see:
				_spot(dx)
			elif blocked(face):
				face = -face
				b.vx = 0.0
				go("idle", 1.0)
			elif state_t <= 0.0:
				go("idle", randf_range(0.8, 1.6))
		"chase":
			b.vx = 0.0
			if not see:
				go("idle", 1.0)
				return
			var want := 1 if dx > 0.0 else -1
			if want != face and adx > 30.0:
				turn_t += dt
				if turn_t > 0.7:
					face = want
					turn_t = 0.0
			else:
				turn_t = 0.0
			if atk_cd <= 0.0 and face == want:
				if adx < 190.0 and absf(dy) < 150.0:
					go("swing_wind", 0.65)
					return
				if adx > 230.0 and adx < 760.0:
					go("slam_wind", 1.0)
					return
			if adx > 150.0 and not blocked(face):
				b.vx = face * chase_speed
		"swing_wind":
			b.vx = 0.0
			if state_t <= 0.0:
				go("swing", 0.25)
				hit_done = false
				hit_m = false
				b.vx = face * 220.0
				Sfx.play("swing", 0.8, 0.6)
		"swing":
			b.vx = U.approach(b.vx, 0.0, 900.0 * dt)
			var hb := Rect2(b.right() - 10.0 if face > 0 else b.left() - 140.0, b.y - b.h + 10.0, 150.0, b.h - 20.0)
			if not hit_done and hb.intersects(p.rect()) and p.hurt(1, b.x):
				hit_done = true
			if not hit_m and Minions.strike(g, hb, b.x, 2):
				hit_m = true
			if state_t <= 0.0:
				atk_cd = randf_range(1.4, 2.2) * Settings.pace_mul()
				go("chase", 0.0)
		"slam_wind":
			b.vx = 0.0
			if state_t <= 0.0:
				_slam()
				go("recover", 0.8)
		"recover":
			b.vx = 0.0
			if state_t <= 0.0:
				atk_cd = randf_range(1.2, 2.0) * Settings.pace_mul()
				go("chase", 0.0)

# schianto: due onde d'urto rasoterra, una per lato, da saltare
func _slam() -> void:
	Sfx.play("slam")
	Fx.I.shake(18.0, 0.4)
	Fx.I.pulse(Vector2(b.x + face * 70.0, b.y - 10.0), 380.0, 0.35, Color(0.9, 0.6, 0.3), 1.4, true)
	for d in [-1.0, 1.0]:
		var pr := Proj.new()
		pr.setup(g, "wave", false, Vector2(b.x + d * 80.0, b.y - 28.0), Vector2(d * 520.0, 0.0), 26.0, 1, 2.2)
		g.add_proj(pr)
	Fx.I.burst(Vector2(b.x + face * 90.0, b.y), 22, {"ang": -PI / 2.0, "spread": 2.6, "speed": [160.0, 600.0], "life": [0.3, 0.8], "size": [8.0, 22.0], "colors": [Color(0.55, 0.5, 0.7), Color(0.36, 0.33, 0.5), Color(0.9, 0.7, 0.4)], "add": false, "grav": 1500.0, "coll": true})
