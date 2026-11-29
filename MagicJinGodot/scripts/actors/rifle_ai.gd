class_name RifleAI
extends RefCounted
# Cervello dello scheletro fuciliere: tiene le distanze, prende la mira col raggio rosso, la blocca, spara e ricarica.
# Chi lo affronta ha sempre un avviso: raggio sottile mentre insegue, raggio acceso e fisso negli ultimi istanti.

const WIND := 1.05          # secondi di mira (si moltiplicano per Settings.telegraph_mul())
const LOCK := 0.3           # negli ultimi istanti la mira non segue piu' la strega: e' il momento di schivare
const RELOAD := 2.2
const SPEED := 2000.0
const NEAR := 320.0         # sotto questa distanza arretra
const FAR := 760.0          # sopra questa distanza si avvicina
const MAX_AIM := 1.0        # inclinazione massima della canna (radianti)

# angolo (positivo verso il basso) dalla spalla al centro della strega
static func aim_to_player(e: Skeleton) -> float:
	var o := e.view.butt_world()
	var t := e.g.player.mid()
	return atan2(t.y - o.y, maxf(absf(t.x - o.x), 4.0))

static func chase(e: Skeleton, dt: float, dx: float, adx: float, see: bool) -> void:
	if not see:
		e.lost_t += dt
		if e.lost_t > 2.5:
			e.go("patrol", 2.0)
			return
	else:
		e.lost_t = 0.0
	e.face = 1 if dx > 0.0 else -1
	e.b.vx = 0.0
	if adx < NEAR and e.ground_ahead(-e.face) and not e.wall_ahead(-e.face):
		e.b.vx = -e.face * e.chase_speed                        # arretra per non farsi raggiungere
	elif (adx > FAR or not see) and adx > 140.0 and not e.blocked(e.face):
		e.b.vx = e.face * e.chase_speed * 0.8
	if see and e.atk_cd <= 0.0 and absf(aim_to_player(e)) <= MAX_AIM:
		e.b.vx = 0.0
		e.aim_locked = false
		e.go("windup", WIND * Settings.telegraph_mul())
		Sfx.play("aim", 0.5)

static func windup(e: Skeleton, dx: float) -> void:
	if not e.aim_locked:
		e.face = 1 if dx > 0.0 else -1
		e.aim_ang = clampf(aim_to_player(e), -MAX_AIM, MAX_AIM)
		if e.state_t <= LOCK:
			e.aim_locked = true
			Sfx.play("ping", 0.4, 2.2, 0.02)                    # un tic: la mira e' bloccata
	if e.state_t <= 0.0:
		fire(e)

static func fire(e: Skeleton) -> void:
	var v := e.view
	var m := v.muzzle_world()
	var d := Vector2(float(e.face) * cos(e.aim_ang), sin(e.aim_ang))
	var pr := Proj.new()
	pr.setup(e.g, "bullet", false, m, d * SPEED, 5.0, 1, 0.9)
	e.g.add_proj(pr)
	var dist := e.g.player.mid().distance_to(m)
	Sfx.play("shot", clampf(1.15 - dist / 1700.0, 0.4, 1.0))
	if dist < 900.0:
		Fx.I.shake(5.0, 0.1)
	var ang := d.angle()
	Fx.I.burst(m, 9, {"ang": ang, "spread": 0.3, "speed": [260.0, 980.0], "life": [0.06, 0.18], "size": [6.0, 14.0], "colors": [Color(1.0, 0.95, 0.7), Color(1.0, 0.65, 0.2)], "drag": 3.0})
	Fx.I.burst(m, 7, {"ang": ang, "spread": 0.55, "speed": [30.0, 240.0], "life": [0.9, 1.8], "size": [18.0, 44.0], "colors": [Color(0.5, 0.5, 0.56, 0.5)], "add": false, "grav": -50.0, "drag": 2.0, "end": 1.9})
	v.recoil = 1.0
	v.flash_t = 0.09
	v.flash_pos = m - e.position
	v.flash_dir = d
	e.aim_locked = false
	e.cocked = false
	if e.ground_ahead(-e.face) and not e.wall_ahead(-e.face):
		e.b.vx = -e.face * 150.0                                # il rinculo lo spinge indietro di un passo
	e.go("reload", RELOAD * Settings.pace_mul())

static func recharge(e: Skeleton, dt: float, dx: float, adx: float) -> void:   # (non "reload": e' un metodo di GDScript)
	var el := e.state_max - e.state_t                            # secondi dall'inizio della ricarica
	if el < 0.25:
		e.b.vx = U.approach(e.b.vx, 0.0, 800.0 * dt)
	else:
		e.face = 1 if dx > 0.0 else -1
		e.b.vx = 0.0
		if adx < NEAR and e.ground_ahead(-e.face) and not e.wall_ahead(-e.face):
			e.b.vx = -e.face * e.chase_speed * 0.85
	if not e.cocked and e.state_t < e.state_max * 0.45:
		e.cocked = true
		Sfx.play("cock", clampf(1.2 - adx / 1500.0, 0.35, 0.9))
	if e.state_t <= 0.0:
		e.atk_cd = randf_range(0.1, 0.5) * Settings.pace_mul()
		e.go("chase", 0.0)
