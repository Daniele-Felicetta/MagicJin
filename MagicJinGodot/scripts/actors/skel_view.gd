class_name SkelView
extends Node2D
# Aspetto degli scheletri (guerriero, arciere, scudiero, re): posa procedurale a "stop-motion".

var e: Enemy
var kind := "warrior"
var s := 1.0
var fv := -1.0
var tt := randf() * 10.0
var phase := 0.0
var lean := 0.0
var pelvis := Vector2()
var chest := Vector2()
var skull := Vector2()
var sh_f := Vector2()
var sh_b := Vector2()
var elb_f := Vector2()
var elb_b := Vector2()
var hand_f := Vector2()
var hand_b := Vector2()
var knee_f := Vector2()
var knee_b := Vector2()
var foot_f := Vector2()
var foot_b := Vector2()
var weapon_ang := -0.5
var weapon_dir := Vector2.RIGHT
var jaw := 0.0
var head_tilt := 0.0
var rags: Array = []
var glow: SkelGlow
var eye_col := Color(0.55, 1.0, 0.48)
var rag_col := Color(0.28, 0.14, 0.1)
var bow_pull := 0.0
# fuciliere
var rb := Vector2()          # calcio del fucile (locale, con rinculo)
var rb_s := Vector2()        # calcio "a riposo" (smorzato verso la postura)
var ang_s := 0.0
var recoil := 0.0
var flash_t := 0.0           # lampo alla bocca
var flash_pos := Vector2()   # relativo alla posizione dello scheletro
var flash_dir := Vector2.RIGHT
var laser_len := 0.0
var dt_v := 0.016

func _ready() -> void:
	glow = SkelGlow.new()
	glow.view = self
	glow.material = U.add_mat()
	glow.z_index = 1
	add_child(glow)

func build(owner_e: Enemy, k: String, scale_f: float) -> void:
	e = owner_e
	kind = k
	s = scale_f
	fv = float(e.face)
	match kind:
		"warrior":
			eye_col = Color(0.55, 1.0, 0.48)
			rag_col = Color(0.30, 0.13, 0.10)
		"archer":
			eye_col = Color(1.0, 0.82, 0.43)
			rag_col = Color(0.12, 0.22, 0.14)
		"shield":
			eye_col = Color(1.0, 0.35, 0.35)
			rag_col = Color(0.14, 0.16, 0.24)
		"rifle":
			eye_col = Color(0.5, 0.78, 1.0)
			rag_col = Color(0.30, 0.07, 0.08)
		"bomber":
			eye_col = Color(1.0, 0.62, 0.2)
			rag_col = Color(0.36, 0.17, 0.05)
		"digger":
			eye_col = Color(0.85, 1.0, 0.35)
			rag_col = Color(0.15, 0.11, 0.08)
		_:
			eye_col = Color(0.45, 1.0, 0.65)
			rag_col = Color(0.25, 0.12, 0.35)
	rags.clear()
	for i in 3:
		rags.append(Chain.new(4, e.position, 9.0 * s, 700.0, 0.97, 0.05))
	phase = randf() * 6.0

func Lc(v: Vector2) -> Vector2:
	return Vector2(v.x * fv * s, v.y * s)

func Wp(v: Vector2) -> Vector2:
	return e.position + Lc(v)

func prog() -> float:
	return e.state_prog()

# fuciliere: calcio e bocca del fucile in coordinate del mondo (usano la direzione logica, non il ribaltamento grafico)
func butt_world() -> Vector2:
	return e.position + Vector2(rb.x * float(e.face) * s, rb.y * s)

func muzzle_world() -> Vector2:
	var m := rb + Vector2.from_angle(weapon_ang) * SkelRifle.LEN
	return e.position + Vector2(m.x * float(e.face) * s, m.y * s)

func tick_view(dt: float) -> void:
	tt += dt
	dt_v = dt
	recoil = maxf(0.0, recoil - dt * 3.2)
	flash_t = maxf(0.0, flash_t - dt)
	fv = move_toward(fv, float(e.face), dt * 9.0)
	var sp := clampf(absf(e.b.vx) / maxf(e.chase_speed, 1.0), 0.0, 1.4)
	phase += absf(e.b.vx) * dt * 0.042 / s
	var st := e.pose_state()
	var p := prog()
	# "stop-motion": la fase di corsa è quantizzata per dare uno scatto meccanico
	var ph := lerpf(phase, floorf(phase * 3.0) / 3.0, 0.65)
	var lean_t := 0.0
	var bob := sin(tt * 1.7) * 1.2 * (1.0 - sp)
	if st == "windup":
		lean_t = -0.18 * minf(p * 2.0, 1.0)
	elif st == "windup2":
		lean_t = -0.26
	elif st == "attack":
		lean_t = 0.28
	elif st == "stun":
		lean_t = -0.3
	elif sp > 0.1:
		lean_t = 0.08 * sp
	if kind == "rifle":
		lean_t = SkelRifle.lean_target(self, st, sp)
	lean = U.damp(lean, lean_t, 16.0, dt)
	pelvis = Vector2(0.0, -54.0 + bob + absf(sin(ph * PI)) * 2.5 * sp)
	chest = pelvis + Vector2(sin(lean) * 38.0, -cos(lean) * 38.0)
	var aim_h := 0.0
	if (kind == "archer" and (st == "windup" or st == "chase")) or (kind == "rifle" and st == "windup"):
		aim_h = clampf(e.aim_ang, -0.6, 0.6) * 0.2
	head_tilt = lerpf(head_tilt, (-0.22 if st == "stun" else 0.0) + sin(tt * 0.9) * 0.05 + aim_h + (-0.25 if st == "windup" and kind != "archer" and kind != "rifle" else 0.0), minf(1.0, dt * 10.0))
	skull = chest + Vector2(3.0 + sin(lean) * 4.0, -16.0)
	jaw = 0.0
	if st == "windup" or st == "attack" or st == "windup2":
		jaw = 0.5 + 0.5 * sin(tt * 40.0)
	elif st == "stun" or st == "dead":
		jaw = 0.9
	else:
		jaw = maxf(0.0, sin(tt * 3.0 + e.t) - 0.85) * 3.0
	if kind == "rifle":
		jaw = 0.0 if st == "windup" else maxf(jaw, recoil * 1.1)     # mentre mira stringe i denti, allo sparo la mascella scatta
	sh_f = chest + Vector2(2.0, 2.0)
	sh_b = chest + Vector2(-3.0, 3.0)
	_weapon_pose(st, p, sp, ph)
	elb_f = U.ik2(sh_f, hand_f, 21.0, 20.0, 1.0)
	elb_b = U.ik2(sh_b, hand_b, 21.0, 20.0, 1.0)
	var s1 := sin(ph * TAU)
	var c1 := cos(ph * TAU)
	if e.b.on_ground:
		foot_f = Vector2(5.0 + s1 * 17.0 * sp, -maxf(0.0, c1) * 10.0 * sp)
		foot_b = Vector2(-5.0 - s1 * 17.0 * sp, -maxf(0.0, -c1) * 10.0 * sp)
	else:
		foot_f = pelvis + Vector2(7.0, 38.0)
		foot_b = pelvis + Vector2(-6.0, 32.0)
	knee_f = U.ik2(pelvis + Vector2(3, 2), foot_f, 27.0, 27.0, -1.0)
	knee_b = U.ik2(pelvis + Vector2(-3, 2), foot_b, 27.0, 27.0, -1.0)
	for i in rags.size():
		var base: Vector2
		var rest := Vector2(-0.2 * fv, 1.0)
		if i == 2:
			base = Wp(sh_b + Vector2(-1.0, 1.0))
			rest = Vector2(-0.5 * fv, 0.9)
		else:
			base = Wp(pelvis + Vector2(-4.0 + i * 7.0, 2.0))
		rags[i].step(base, dt, rest.normalized(), Vector2(30.0 * fv * -1.0, 0.0))
	if kind == "rifle":
		SkelRifle.laser(self, st)
	if glow != null:
		Redraw.req_lazy(glow, self)
	Redraw.req_lazy(self)

func _weapon_pose(st: String, p: float, sp: float, ph: float) -> void:
	var arm_swing := sin(ph * TAU) * 6.0 * sp
	hand_b = pelvis + Vector2(-6.0 - arm_swing, -8.0)
	hand_f = pelvis + Vector2(7.0 + arm_swing, -8.0)
	bow_pull = 0.0
	match kind:
		"rifle":
			SkelRifle.pose(self, st, ph)
		"bomber":
			var lift := -6.0 if st == "windup" else 0.0
			hand_f = chest + Vector2(25.0, 11.0 + lift + sin(ph * TAU) * 3.0 * sp)
			hand_b = chest + Vector2(12.0, 17.0 + lift)
			weapon_dir = Vector2.RIGHT
		"warrior", "king", "digger":
			var a := -0.5 + sin(tt * 1.1) * 0.04
			if st == "windup":
				a = -2.3 + sin(tt * 40.0) * 0.05
			elif st == "windup2":
				a = -1.75 + sin(tt * 30.0) * 0.06
			elif st == "attack":
				a = lerpf(-2.3, 1.2, clampf(p * 1.6, 0.0, 1.0))
			elif st == "stun":
				a = -1.0
			weapon_ang = a
			weapon_dir = Vector2.from_angle(a)
			hand_f = sh_f + weapon_dir * 20.0 + Vector2(2.0, 4.0)
		"archer":
			var aim := 0.0
			if st == "windup" or st == "chase":
				aim = clampf(e.aim_ang, -0.9, 0.9)
			weapon_ang = aim
			weapon_dir = Vector2.from_angle(aim)
			bow_pull = clampf(p, 0.0, 1.0) * 14.0 if st == "windup" else 0.0
			hand_f = sh_f + weapon_dir * 26.0
			hand_b = sh_f + weapon_dir * (26.0 - 4.0 - bow_pull)
			if st != "windup" and st != "chase":
				hand_f = pelvis + Vector2(9.0 + arm_swing, -14.0)
				hand_b = pelvis + Vector2(-6.0 - arm_swing, -8.0)
				weapon_dir = Vector2.from_angle(-0.1)
		_:
			# scudiero: scudo avanti, ascia dietro
			var sx := 14.0 + (6.0 if st == "attack" else (-3.0 if st == "windup" else 0.0))
			hand_f = chest + Vector2(sx, 14.0)
			var a := -0.9
			if st == "windup":
				a = -2.4 + sin(tt * 40.0) * 0.05
			elif st == "attack":
				a = lerpf(-2.4, 1.0, clampf(p * 1.5, 0.0, 1.0))
			weapon_ang = a
			weapon_dir = Vector2.from_angle(a)
			hand_b = sh_b + weapon_dir * 17.0

func _draw() -> void:
	var _p := Prof.t0()
	_draw_impl()
	Prof.add("SkelView", _p)

func _draw_impl() -> void:
	if e == null:
		return
	SkelArt.draw(self)
