class_name Minion
extends Enemy
# Servo d'ombra: uno scheletro risvegliato dalla strega. Combatte per lei finche' l'incantesimo regge.

const REACH := 92.0
const DMG := 2

var life := 20.0
var atk_cd := 0.4
var hit_done := false
var clip_mat: ShaderMaterial
var slot := 0
var stuck_t := 0.0

func setup(game: Game, feet: Vector2, slot_i: int, life_s: float) -> void:
	kind = "minion"
	init_enemy(game, feet, 40.0, 116.0)
	slot = slot_i
	life = life_s
	hp = 6
	max_hp = 6
	chase_speed = 300.0
	face = game.player.face
	rise = 0.85
	rise_max = 0.85
	go("idle", 0.0)
	fire_light.color = Color(0.3, 1.0, 0.75)
	fire_light.energy = 0.9
	fire_light.texture_scale = 2.6
	view = SkelView.new()
	clip_mat = ShaderMaterial.new()
	clip_mat.shader = load("res://shaders/clip_y.gdshader")
	clip_mat.set_shader_parameter("clip_y", b.y + 4.0)
	view.material = clip_mat
	add_child(view)
	view.build(self, "warrior", 1.0)
	view.eye_col = Color(0.35, 1.0, 0.95)
	view.rag_col = Color(0.08, 0.28, 0.3)
	view.modulate = Color(0.6, 1.0, 0.9, 0.97)
	Sfx.play("raise", 0.9)

func ground_ahead(d: float) -> bool:
	var x := (b.right() + 12.0) if d > 0.0 else (b.left() - 12.0)
	return g.level.ground_at(floori(x / 64.0), floori((b.y + 8.0) / 64.0))

func wall_ahead(d: float) -> bool:
	var x := (b.right() + 8.0) if d > 0.0 else (b.left() - 8.0)
	var tx := floori(x / 64.0)
	return g.level.solid_at(tx, floori((b.y - 16.0) / 64.0)) or g.level.solid_at(tx, floori((b.y - b.h + 8.0) / 64.0))

# i servi non si ustionano, non si stordiscono con le magie: i colpi dei nemici passano da take()
func hurt(_dmg: int, _o: Dictionary = {}) -> String:
	return "ignored"

func take(n: int, from_x: float) -> void:
	if dead or rise > 0.0:
		return
	hp -= n
	flash = 0.14
	stun = 0.14
	b.vx = U.sgn(b.x - from_x) * 240.0
	Sfx.play("hit", 0.5)
	Fx.I.burst(mid(), 5, {"speed": [80.0, 320.0], "life": [0.2, 0.4], "size": [3.0, 7.0], "colors": [Color(0.7, 1.0, 0.9), Color(0.3, 0.9, 0.7)]})
	if hp <= 0:
		crumble(true)

func crumble(loud: bool) -> void:
	if dead:
		return
	dead = true
	var m := mid()
	g.debris.skeleton_burst(m, 0.0, false)
	Fx.I.burst(m, 16, {"speed": [60.0, 360.0], "life": [0.4, 0.9], "size": [8.0, 18.0], "colors": [Color(0.4, 1.0, 0.85), Color(0.2, 0.7, 0.9)], "grav": -160.0, "drag": 1.2})
	Fx.I.pulse(m, 200.0, 0.35, Color(0.3, 1.0, 0.8), 0.9)
	if loud:
		Sfx.play("rattle", 0.6)
	if g.has_boon("kamikaze"):                  # dono: i servi esplodono quando cadono
		Minions.blast(g, m)
	fire_light.energy = 0.0

func tick(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt)
	if rise > 0.0:
		rise -= dt
		clip_mat.set_shader_parameter("clip_y", b.y + 4.0 if rise > 0.0 else 1.0e9)
		view.position.y = clampf(rise / rise_max, 0.0, 1.0) * 120.0
		if randf() < dt * 40.0:
			Fx.I.add_l.spawn(Vector2(b.x + randf_range(-22, 22), b.y), Vector2(randf_range(-30, 30), randf_range(-200, -80)), randf_range(0.4, 0.8), randf_range(6.0, 12.0), 2.0, Color(0.5, 1.6, 1.2, 0.9), Color(0.2, 0.9, 0.7, 0.0), 0.0, 0.0, 0, false)
		view.tick_view(dt)
		return
	view.position.y = 0.0
	clip_mat.set_shader_parameter("clip_y", 1.0e9)
	life -= dt
	fire_light.energy = (0.9 if life > 2.0 else 0.9 * life / 2.0) * (0.92 + 0.08 * sin(t * 17.0))
	if life <= 0.0:
		crumble(false)
		return
	if stun > 0.0:
		stun -= dt
	else:
		_think(dt)
	b.vy = minf(b.vy + 3920.0 * dt, 1680.0)
	if stun > 0.0:
		b.vx = U.approach(b.vx, 0.0, 2000.0 * dt)
	g.level.move_body(b, dt)
	position = Vector2(b.x, b.y)
	if b.y > g.level.world_h + 200.0:
		_warp()
	if randf() < dt * 9.0:
		Fx.I.add_l.spawn(Vector2(b.x + randf_range(-16, 16), b.y - randf_range(20, b.h)), Vector2(randf_range(-20, 20), randf_range(-90, -30)), randf_range(0.4, 0.8), randf_range(4.0, 8.0), 2.0, Color(0.5, 1.6, 1.2, 0.8), Color(0.2, 0.9, 0.7, 0.0), 0.0, 0.0, 0, false)
	view.tick_view(dt)

func _target():
	var best = null
	var bd := 760.0
	for e in g.enemies:
		if e.dead or e.untargetable or e.state == "dormant" or e.rise > 0.0:
			continue
		var d := absf(e.b.x - b.x)
		if d < bd and absf(e.b.y - b.y) < 300.0 and not g.level.ray(b.x, b.y - 60.0, e.b.x, e.b.y - 60.0):
			bd = d
			best = e
	return best

func _think(dt: float) -> void:
	atk_cd -= dt
	state_t -= dt
	match state:
		"windup":
			b.vx = 0.0
			if state_t <= 0.0:
				go("attack", 0.2)
				hit_done = false
				b.vx = face * 260.0
				Sfx.play("swing", 0.6)
		"attack":
			b.vx = U.approach(b.vx, 0.0, 1200.0 * dt)
			if not hit_done:
				var bx := b.right() - 8.0 if face > 0 else b.left() - 56.0
				var hb := Rect2(bx, b.y - b.h + 4.0, 64.0, b.h - 12.0)
				for e in g.enemies:
					if e.dead or e.untargetable or e.state == "dormant" or e.rise > 0.0 or not hb.intersects(e.rect()):
						continue
					e.hurt(DMG, {"from_x": b.x, "kb": 0.9, "stun": 0.25, "spirit": true})
					hit_done = true
			if state_t <= 0.0:
				atk_cd = 0.75
				go("idle", 0.0)
		_:
			_walk(dt)

func _walk(dt: float) -> void:
	var p := g.player
	var tg = _target()
	var spd := chase_speed
	var want_x := b.x
	if tg != null:
		var dx: float = tg.b.x - b.x
		face = 1 if dx > 0.0 else -1
		if absf(dx) < REACH and absf(tg.mid().y - mid().y) < 110.0:
			b.vx = 0.0
			if atk_cd <= 0.0:
				go("windup", 0.3)
			return
		want_x = tg.b.x
	else:
		want_x = p.b.x - float(p.face) * (120.0 + float(slot) * 80.0)
		spd = 270.0 + clampf(absf(p.b.x - b.x) - 300.0, 0.0, 300.0)
		var far := absf(p.b.x - b.x) > 1100.0 or absf(p.b.y - b.y) > 460.0
		if far or (stuck_t > 1.4 and p.b.on_ground):
			_warp()
			return
	var d := want_x - b.x
	if absf(d) < 26.0 or (tg == null and absf(d) < 60.0):
		b.vx = 0.0
		stuck_t = 0.0
		if tg == null:
			face = p.face
		return
	var dirn := 1 if d > 0.0 else -1
	face = dirn
	if not ground_ahead(dirn) and b.on_ground:
		b.vx = 0.0
		stuck_t += dt
		return
	b.vx = dirn * spd
	if wall_ahead(dirn) and b.on_ground:
		b.vy = -1000.0
	if absf(b.vx) < 5.0 or (tg == null and absf(p.b.x - b.x) > 400.0 and wall_ahead(dirn)):
		stuck_t += dt
	else:
		stuck_t = maxf(0.0, stuck_t - dt)

# il servo raggiunge la strega in un lampo di rune
func _warp() -> void:
	var p := g.player
	Fx.I.burst(mid(), 10, {"speed": [60.0, 260.0], "life": [0.3, 0.6], "size": [6.0, 12.0], "colors": [Color(0.4, 1.0, 0.85), Color(0.2, 0.7, 0.9)]})
	b.x = p.b.x - float(p.face) * (110.0 + float(slot) * 70.0)
	b.y = p.b.y
	b.vx = 0.0
	b.vy = 0.0
	stuck_t = 0.0
	position = Vector2(b.x, b.y)
	reset_physics_interpolation()
	Fx.I.burst(mid(), 10, {"speed": [60.0, 260.0], "life": [0.3, 0.6], "size": [6.0, 12.0], "colors": [Color(0.4, 1.0, 0.85), Color(0.2, 0.7, 0.9)]})
