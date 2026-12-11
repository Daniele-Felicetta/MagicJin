class_name Skeleton
extends Enemy
# Scheletri: guerriero, arciere, scudiero. IA: riposo, pattuglia, inseguimento, preparazione e attacco.

const SK := {
	"warrior": {"hp": 8, "patrol": 120.0, "chase": 248.0, "sight": 560.0, "score": 100, "mana": 0.6, "hp_drop": 0.12},
	"archer": {"hp": 5, "patrol": 72.0, "chase": 160.0, "sight": 860.0, "score": 150, "mana": 0.7, "hp_drop": 0.18},
	"shield": {"hp": 14, "patrol": 88.0, "chase": 168.0, "sight": 600.0, "score": 250, "mana": 0.9, "hp_drop": 0.3},
	"rifle": {"hp": 6, "patrol": 70.0, "chase": 150.0, "sight": 900.0, "score": 220, "mana": 0.8, "hp_drop": 0.22},
	"bomber": {"hp": 5, "patrol": 110.0, "chase": 290.0, "sight": 640.0, "score": 180, "mana": 0.55, "hp_drop": 0.15},
}

var patrol_speed := 120.0
var sight := 560.0
var atk_cd := 0.5
var walk_t := 0.0
var hit_done := false
var hit_m := false          # il colpo ha gia' ferito un servo della strega
var turn_t := 0.0
var lost_t := 0.0
var dormant := false
var clip_mat: ShaderMaterial
var aim_locked := false     # fuciliere: la mira non segue piu' la strega, lo sparo e' imminente
var cocked := false         # fuciliere: ha gia' armato il cane durante la ricarica

func setup(game: Game, k: String, feet: Vector2, is_dormant: bool = false) -> void:
	kind = k
	init_enemy(game, feet, 40.0, 116.0)
	var S: Dictionary = SK[k]
	hp = maxi(1, roundi(float(S["hp"]) * Settings.enemy_hp_mul()))
	max_hp = hp
	score_v = S["score"]
	sight = S["sight"]
	patrol_speed = S["patrol"]
	chase_speed = S["chase"]
	loot_mana = S["mana"]
	loot_hp = S["hp_drop"]
	face = -1 if randf() < 0.5 else 1
	atk_cd = randf_range(0.3, 1.0) * Settings.pace_mul()
	go("idle", randf_range(0.2, 1.2))
	view = SkelView.new()
	view.z_index = 0
	clip_mat = ShaderMaterial.new()
	clip_mat.shader = load("res://shaders/clip_y.gdshader")
	clip_mat.set_shader_parameter("clip_y", 1.0e9)
	view.material = clip_mat
	add_child(view)
	view.build(self, k, 1.0)
	dormant = is_dormant
	if dormant:
		visible = false
		state = "dormant"

func ground_ahead(d: float) -> bool:
	var x := (b.right() + 12.0) if d > 0.0 else (b.left() - 12.0)
	return g.level.ground_at(floori(x / 64.0), floori((b.y + 8.0) / 64.0))

func wall_ahead(d: float) -> bool:
	var x := (b.right() + 8.0) if d > 0.0 else (b.left() - 8.0)
	var tx := floori(x / 64.0)
	return g.level.solid_at(tx, floori((b.y - 16.0) / 64.0)) or g.level.solid_at(tx, floori((b.y - b.h + 8.0) / 64.0))

func blocked(d: float) -> bool:
	return wall_ahead(d) or not ground_ahead(d)

func spot(dx: float) -> void:
	face = 1 if dx > 0.0 else -1
	go("chase", 0.0)
	lost_t = 0.0
	Sfx.play("spot", 0.5)

func hurt(dmg: int, o: Dictionary = {}) -> String:
	if kind == "shield" and not o.has("pierce") and not o.has("dot") and o.has("from_x") and rise <= 0.0 and (float(o["from_x"]) - b.x) * face > 0.0:
		Sfx.play("clang")
		flash_shield = 0.12
		Fx.I.burst(Vector2(b.x + face * 28.0, mid().y - 8.0), 9, {"speed": [120.0, 480.0], "life": [0.1, 0.3], "size": [4.0, 9.0], "colors": [Color.WHITE, Color(1.0, 0.88, 0.54), Color(0.62, 0.71, 1.0)], "kind": 1, "energy": 2.0})
		return "block"
	var was := state
	var r := super.hurt(dmg, o)
	if r == "hit" and not o.has("dot"):
		if was == "windup":
			aim_locked = false
			go("chase", 0.0)
			atk_cd = maxf(atk_cd, 0.6)
		if was == "idle" or was == "patrol":
			face = int(U.sgn(float(o.get("from_x", g.player.b.x)) - b.x)) if o.has("from_x") else face
			if face == 0:
				face = 1
			go("chase", 0.0)
	return r

func trigger_rise() -> void:
	dormant = false
	visible = true
	rise = 1.3
	rise_max = 1.3
	state = "idle"
	Sfx.play("rise")
	Fx.I.shake(5.0, 0.4)
	Fx.I.burst(Vector2(b.x, b.y), 14, {"ang": -PI / 2.0, "spread": 1.6, "speed": [100.0, 360.0], "life": [0.4, 0.9], "size": [10.0, 24.0], "colors": [Color(0.2, 0.15, 0.1, 0.8), Color(0.3, 0.24, 0.18, 0.8)], "add": false, "grav": 700.0, "end": 0.5})

func tick(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt)
	flash_shield = maxf(0.0, flash_shield - dt)
	bar_t = maxf(0.0, bar_t - dt)
	if state == "dormant":
		var p := g.player
		if not p.dead and absf(p.b.x - b.x) < 400.0 and absf(p.b.y - b.y) < 360.0:
			trigger_rise()
		return
	if rise > 0.0:
		rise -= dt
		clip_mat.set_shader_parameter("clip_y", b.y + 4.0 if rise > 0.0 else 1.0e9)
		view.position.y = clampf(rise / rise_max, 0.0, 1.0) * 120.0
		if randf() < dt * 30.0:
			Fx.I.burst(Vector2(b.x + randf_range(-20, 20), b.y), 1, {"ang": -PI / 2.0, "spread": 1.0, "speed": [60.0, 200.0], "life": [0.3, 0.6], "size": [6.0, 14.0], "colors": [Color(0.55, 0.5, 0.7, 0.6), Color(0.36, 0.33, 0.5, 0.6)], "add": false, "grav": 480.0})
		view.tick_view(dt)
		return
	view.position.y = 0.0
	clip_mat.set_shader_parameter("clip_y", 1.0e9)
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
	view.tick_view(dt)

func think(dt: float) -> void:
	if g.args.has("noai"):
		b.vx = 0.0
		return
	var p := g.player
	var dx := p.b.x - b.x
	var dy := p.mid().y - mid().y
	var adx := absf(dx)
	var see := not p.dead and adx < sight and absf(dy) < (440.0 if kind == "rifle" else 240.0) and not g.level.ray(b.x, b.y - b.h + 24.0, p.b.x, p.mid().y)
	state_t -= dt
	atk_cd -= dt
	match state:
		"idle":
			b.vx = 0.0
			if see:
				spot(dx)
			elif state_t <= 0.0:
				go("patrol", randf_range(2.0, 4.0))
		"patrol":
			b.vx = face * patrol_speed
			if see:
				spot(dx)
			elif blocked(face):
				face = -face
				b.vx = 0.0
				go("idle", randf_range(0.4, 1.0))
			elif state_t <= 0.0:
				go("idle", randf_range(0.5, 1.2))
		"chase":
			_chase(dt, dx, dy, adx, see)
		"windup":
			b.vx = 0.0
			if kind == "rifle":
				RifleAI.windup(self, dx)
				return
			if kind == "archer":
				face = 1 if dx > 0.0 else -1
				aim_ang = atan2(p.mid().y - (b.y - 92.0), maxf(adx, 4.0))
			if state_t <= 0.0:
				if kind == "archer":
					_shoot()
				else:
					go("attack", 0.2)
					hit_done = false
					hit_m = false
					b.vx = face * 240.0
					Sfx.play("swing")
		"reload":
			RifleAI.recharge(self, dt, dx, adx)
		"attack":
			b.vx = U.approach(b.vx, 0.0, 1200.0 * dt)
			if not hit_done:
				var bx := b.right() - 8.0 if face > 0 else b.left() - 56.0
				var hb := Rect2(bx, b.y - b.h + 4.0, 64.0, b.h - 12.0)
				if hb.intersects(p.rect()) and p.hurt(1, b.x):
					hit_done = true
				if not hit_m and Minions.strike(g, hb, b.x):
					hit_m = true
			if state_t <= 0.0:
				atk_cd = randf_range(0.7, 1.3) * Settings.pace_mul()
				go("chase", 0.0)

func _chase(dt: float, dx: float, dy: float, adx: float, see: bool) -> void:
	if kind == "rifle":
		RifleAI.chase(self, dt, dx, adx, see)
		return
	if not see:
		lost_t += dt
		if lost_t > 2.5:
			go("patrol", 2.0)
			return
	else:
		lost_t = 0.0
	var want := 1 if dx > 0.0 else -1
	if kind == "archer":
		face = want
		b.vx = 0.0
		if adx < 256.0 and ground_ahead(-face) and not wall_ahead(-face):
			b.vx = -face * chase_speed
		if see and atk_cd <= 0.0:
			b.vx = 0.0
			go("windup", 0.8)
		return
	if want != face and adx > 20.0:
		if kind == "shield":
			turn_t += dt
			if turn_t > 0.55:
				face = want
				turn_t = 0.0
		else:
			face = want
	else:
		turn_t = 0.0
	b.vx = 0.0
	var reach := 100.0 if kind == "shield" else 92.0
	if adx < reach and absf(dy) < 96.0 and atk_cd <= 0.0 and face == want:
		go("windup", 0.55 if kind == "shield" else 0.42)
		return
	if adx > reach - 24.0 and not blocked(face):
		b.vx = face * chase_speed

func _shoot() -> void:
	var p := g.player
	var sx := b.x + face * 28.0
	var sy := b.y - 92.0
	var d := p.mid() - Vector2(sx, sy)
	var dist := maxf(d.length(), 1.0)
	var pr := Proj.new()
	pr.setup(g, "arrow", false, Vector2(sx, sy), d / dist * 700.0, 8.0, 1, 2.4)
	g.add_proj(pr)
	Sfx.play("arrow")
	atk_cd = randf_range(1.5, 2.3) * Settings.pace_mul()
	go("chase", 0.0)
