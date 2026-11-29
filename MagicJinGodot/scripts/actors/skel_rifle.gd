class_name SkelRifle
extends RefCounted
# Posa del fuciliere: fucile a tracolla, in guardia, in spalla (mira) e in ricarica. Calcola calcio, canna, mani e raggio rosso.
# Tutte le coordinate sono locali allo scheletro (x = avanti, y = giu') come nel resto di SkelView.

const LEN := 98.0       # dal calcio alla bocca
const HAND_F := 24.0    # mano sul grilletto (distanza dal calcio)
const HAND_B := 40.0    # mano che sostiene la canna

static func pose(v: SkelView, st: String, ph: float) -> void:
	var e := v.e
	var butt: Vector2
	var ang: float
	var pump := 0.0
	match st:
		"windup":
			butt = v.sh_f + Vector2(-2.0, -6.0)                  # calcio nell'incavo della spalla
			ang = e.aim_ang
		"reload":
			butt = v.pelvis + Vector2(9.0, -12.0)                # fucile quasi in verticale: la mano libera pompa la bacchetta
			ang = -1.42
			pump = 8.0 + sin(v.tt * 12.0) * 9.0
		"chase":
			butt = v.sh_f + Vector2(-3.0, 12.0)                  # in guardia, canna verso la strega
			ang = clampf(RifleAI.aim_to_player(e), -0.7, 0.7) * 0.6 - 0.12
		_:
			butt = v.pelvis + Vector2(1.0, -5.0)                 # a tracolla, canna in alto
			ang = -1.2 + sin(ph * TAU * 2.0) * 0.03 + sin(v.tt * 1.1) * 0.03
	if v.rb_s == Vector2.ZERO:
		v.rb_s = butt
		v.ang_s = ang
	var k := 1.0 - exp(-18.0 * v.dt_v)
	v.rb_s = v.rb_s.lerp(butt, k)
	v.ang_s = lerp_angle(v.ang_s, ang, k)
	# il rinculo scatta subito (non e' smorzato): la canna sale e il calcio rincula
	var a := v.ang_s - 0.4 * v.recoil * v.recoil
	var d := Vector2.from_angle(a)
	v.rb = v.rb_s - d * 12.0 * v.recoil
	v.weapon_ang = a
	v.weapon_dir = d
	v.hand_f = v.rb + d * HAND_F
	v.hand_b = v.rb + d * (HAND_B + pump)

static func lean_target(v: SkelView, st: String, sp: float) -> float:
	var l := 0.08 * sp
	if st == "windup":
		l = 0.06
	elif st == "reload":
		l = 0.12
	return l - 0.3 * v.recoil * v.recoil

# lunghezza del raggio rosso: fino al primo blocco solido (o al massimo di 1400 px)
static func laser(v: SkelView, st: String) -> void:
	if st != "windup":
		v.laser_len = 0.0
		return
	var e := v.e
	var m := v.muzzle_world()
	var d := Vector2(float(e.face) * cos(v.weapon_ang), sin(v.weapon_ang))
	var n := 0.0
	while n < 1400.0:
		n += 24.0
		if e.g.level.solid_px(m.x + d.x * n, m.y + d.y * n):
			break
	v.laser_len = n
