class_name WitchView
extends Node2D
# Aspetto della strega: posa procedurale (corsa, salto, lancio), mantello/capelli/gonna verlet.
# Le pose sono in coordinate "in avanti" (x verso dove guarda, y verso il basso, origine ai piedi).

var w: Witch
var fv := 1.0                   # direzione visiva (si gira in modo morbido)
var tt := 0.0
var lean := 0.0
var staff_ang := -1.35
var grip := Vector2(17, -62)
var hip := Vector2(0, -51)
var chest := Vector2(0, -78)
var neck := Vector2(0, -86)
var head := Vector2(1.5, -97)
var sh_f := Vector2()
var sh_b := Vector2()
var hand_f := Vector2()
var hand_b := Vector2()
var elb_f := Vector2()
var elb_b := Vector2()
var foot_f := Vector2()
var foot_b := Vector2()
var knee_f := Vector2()
var knee_b := Vector2()
var staff_butt := Vector2()
var staff_tip := Vector2()
var staff_dir := Vector2.UP
var cloak: Array = []
var hair: Array = []
var skirt: Array = []
var hood_tip: Chain
var charm: Chain
var jaw_open := 0.0             # apertura della mandibola in pixel (urla quando carica)
var trail: Array = []
var glow: WitchGlow
var ghost: WitchGhost
var spell_col := Color(1.0, 0.55, 0.2)
var wind := Vector2.ZERO

func _ready() -> void:
	z_index = Cfg.Z_PLAYER
	ghost = WitchGhost.new()
	ghost.view = self
	ghost.z_index = 1
	ghost.material = U.add_mat()
	ghost.modulate = Color(0.7, 0.62, 1.0, 0.55)
	add_child(ghost)
	glow = WitchGlow.new()
	glow.view = self
	glow.z_index = 2
	glow.material = U.add_mat()
	add_child(glow)

func build(witch: Witch) -> void:
	w = witch
	var o := w.position
	cloak.clear()
	hair.clear()
	skirt.clear()
	for i in 5:
		cloak.append(Chain.new(5, o, 13.0, 760.0, 0.982, 0.05))
	for i in 3:
		hair.append(Chain.new(6, o, 5.0 + float(i) * 1.2, 330.0, 0.97, 0.02))
	for i in 8:
		skirt.append(Chain.new(3, o, 20.0, 900.0, 0.96, 0.16))
	hood_tip = Chain.new(3, o, 8.0, 540.0, 0.97, 0.10)
	charm = Chain.new(3, o, 9.0, 1200.0, 0.98, 0.0)
	snap()

# posizione (locale) dell'orbe di magia, sopra il teschio del bastone
func orb_pos() -> Vector2:
	return Lc(staff_tip + staff_dir * 16.0)

# immagini residue del Passo d'ombra: [posizione nel mondo, direzione, eta']
func trail_push(p: Vector2, f: int) -> void:
	trail.append([p, f, 0.0])
	if trail.size() > 12:
		trail.remove_at(0)

func W(v: Vector2) -> Vector2:
	return w.position + Vector2(v.x * fv, v.y)

func Lc(v: Vector2) -> Vector2:     # pose-locale -> locale del nodo
	return Vector2(v.x * fv, v.y)

func snap() -> void:
	fv = float(w.face)
	for c in cloak:
		c.reset_to(w.position + Vector2(0, -70))
	for c in hair:
		c.reset_to(w.position + Vector2(0, -95))
	for c in skirt:
		c.reset_to(w.position + Vector2(0, -50))
	hood_tip.reset_to(w.position + Vector2(0, -130))
	charm.reset_to(w.position + Vector2(0, -150))

func teleported(delta: Vector2) -> void:
	for c in cloak:
		c.teleport(delta)
	for c in hair:
		c.teleport(delta)
	for c in skirt:
		c.teleport(delta)
	hood_tip.teleport(delta)
	charm.teleport(delta)

func spell_color() -> Color:
	match w.last_spell:
		"arcane":
			return Color(0.72, 0.4, 1.0)
		"soul":
			return Color(0.3, 1.0, 0.6)
	return Color(1.0, 0.56, 0.2)

func update_view(dt: float, wnd: Vector2) -> void:
	tt += dt
	wind = wnd
	spell_col = spell_color()
	fv = move_toward(fv, float(w.face), dt * 11.0)
	var vx := w.b.vx
	var vy := w.b.vy
	var sp := clampf(absf(vx) / Cfg.RUN_SPEED, 0.0, 1.0)
	var air := not w.b.on_ground
	var vrel := vx * w.face / Cfg.RUN_SPEED
	var flinch := clampf(w.hurt_t / 0.3, 0.0, 1.0)
	var dashing := w.dash_t > 0.0
	var sliding := w.wall_slide
	var lean_t := clampf(vrel * 0.17, -0.2, 0.22) - flinch * 0.3
	if air:
		lean_t += clampf(vy / 2400.0, -0.14, 0.16)
	if dashing:
		lean_t = 0.62
	elif sliding:
		lean_t = 0.12
	elif w.skid_t > 0.0:
		lean_t = -0.3
	lean = U.damp(lean, lean_t, 18.0 if dashing else 14.0, dt)
	var casting := w.cast_t > 0.0 or w.charging
	var aim_loc := Vector2(absf(w.aim.x) if casting else 1.0, w.aim.y if casting else 0.0).normalized()
	var aim_ang := aim_loc.angle()
	var ph := w.run_phase
	var bob := 0.0
	if not air:
		bob = absf(sin(ph)) * 3.4 * sp + sin(tt * 1.9) * 1.1 * (1.0 - sp)
	var crouch := clampf(w.squash, -0.3, 0.4) * 24.0
	hip = Vector2(-flinch * 4.0, -51.0 + bob + crouch)
	chest = hip + Vector2(sin(lean) * 27.0, -cos(lean) * 27.0)
	var hl := lean * 0.5 + (aim_ang * 0.22 if casting else 0.0) - flinch * 0.2
	neck = chest + Vector2(sin(hl) * 8.0, -cos(hl) * 8.0)
	head = neck + Vector2(sin(hl) * 10.0 + 1.6, -cos(hl) * 10.0)
	sh_f = chest + Vector2(4.0, 3.0)
	sh_b = chest + Vector2(-4.0, 3.0)
	# bastone: posizione dell'impugnatura e angolo
	var g_t: Vector2
	var a_t: float
	if w.charging:
		var shake := Vector2(sin(tt * 70.0), cos(tt * 63.0)) * 1.5 * w.charge
		a_t = aim_ang
		g_t = chest + Vector2.from_angle(aim_ang) * 20.0 + shake
	elif w.cast_t > 0.0:
		var k := clampf(w.cast_t / 0.22, 0.0, 1.0)
		a_t = aim_ang
		g_t = chest + Vector2.from_angle(aim_ang) * (21.0 - 9.0 * k)
	elif dashing:
		a_t = PI + 0.3
		g_t = chest + Vector2(2.0, 12.0)
	elif sliding:
		a_t = -PI / 2.0 - 0.15
		g_t = chest + Vector2(14.0, -4.0)
	elif air:
		a_t = -PI / 2.0 + 0.75 - clampf(vy / 2500.0, -0.3, 0.3)
		g_t = chest + Vector2(15.0, 12.0)
	elif sp > 0.15:
		a_t = -PI / 2.0 + 0.5 + sin(ph * 2.0) * 0.05
		g_t = chest + Vector2(15.0, 18.0 + sin(ph * 2.0) * 1.5)
	else:
		a_t = -PI / 2.0 + 0.1 + sin(tt * 1.3) * 0.015
		g_t = Vector2(16.0, hip.y - 11.0 + sin(tt * 1.9) * 0.6)
	var sk := 1.0 - exp(-18.0 * dt)
	staff_ang = lerp_angle(staff_ang, a_t, sk)
	grip = grip.lerp(g_t, sk)
	staff_dir = Vector2.from_angle(staff_ang)
	staff_butt = grip - staff_dir * 55.0
	staff_tip = grip + staff_dir * 82.0
	hand_f = grip
	if casting:
		hand_b = chest + Vector2.from_angle(aim_ang + 0.5) * (22.0 + w.charge * 4.0)
	else:
		hand_b = Vector2(-9.0 - sin(ph) * 11.0 * sp - lean * 20.0, hip.y + 4.0 + bob * 0.5 + (abs(cos(ph)) * -3.0) * sp)
		if air:
			hand_b = chest + Vector2(-14.0, 10.0 + clampf(vy / 400.0, -6.0, 8.0))
	if dashing and not casting:
		hand_b = chest + Vector2(-17.0, 6.0)
	elif sliding and not casting:
		hand_b = chest + Vector2(15.0, -17.0)
	elif w.skid_t > 0.0 and not casting:
		hand_b = chest + Vector2(-16.0, 4.0)
	elb_f = U.ik2(sh_f, hand_f, 16.0, 17.0, 1.0)
	elb_b = U.ik2(sh_b, hand_b, 16.0, 17.0, 1.0)
	# gambe
	var s1 := sin(ph)
	var c1 := cos(ph)
	if dashing:
		foot_f = hip + Vector2(-14.0, 22.0)
		foot_b = hip + Vector2(-30.0, 15.0)
	elif sliding:
		foot_f = hip + Vector2(12.0, 28.0)
		foot_b = hip + Vector2(5.0, 32.0)
	elif air:
		var tuck := clampf(-vy / 900.0, 0.0, 1.0) * 0.7 + 0.25
		foot_f = hip + Vector2(9.0, 33.0 - tuck * 16.0)
		foot_b = hip + Vector2(-8.0, 30.0 - tuck * 9.0)
	else:
		foot_f = Vector2(6.0 + s1 * 17.0 * sp, -maxf(0.0, c1) * 11.0 * sp)
		foot_b = Vector2(-5.0 - s1 * 17.0 * sp, -maxf(0.0, -c1) * 11.0 * sp)
	knee_f = U.ik2(hip + Vector2(3, 2), foot_f, 25.0, 25.0, -1.0)
	knee_b = U.ik2(hip + Vector2(-3, 2), foot_b, 25.0, 25.0, -1.0)
	var jaw_t := 0.5 + 0.4 * sin(tt * 1.7)
	if w.charging:
		jaw_t = 3.0 + w.charge * 3.5
	elif w.cast_t > 0.0:
		jaw_t = 2.6
	elif w.hurt_t > 0.0:
		jaw_t = 4.0
	jaw_open = U.damp(jaw_open, jaw_t, 22.0, dt)
	for i in range(trail.size() - 1, -1, -1):
		trail[i][2] += dt
		if trail[i][2] > 0.3:
			trail.remove_at(i)
	_sim(dt, sp)
	if glow != null:
		Redraw.req_always(glow)
		Redraw.req_always(ghost)
	Redraw.req_always(self)

func _sim(dt: float, sp: float) -> void:
	var up_hair := Vector2(0.0, -150.0)
	for i in cloak.size():
		var a := W(chest + Vector2(-4.0 - i * 0.7, -5.0 + i * 5.0))
		cloak[i].step(a, dt, Vector2(-0.3 * fv, 1.0).normalized(), wind)
	for i in hair.size():
		var a := W(head + Vector2(-10.0 + i * 0.8, 5.0 + i * 2.2))
		hair[i].step(a, dt, Vector2((-0.35 - i * 0.12) * fv, 0.9).normalized(), wind * 1.6 + up_hair)
	for i in skirt.size():
		var k := float(i) / float(skirt.size() - 1)
		var a := W(hip + Vector2(lerpf(-13.0, 13.0, k), 0.0))
		skirt[i].step(a, dt, Vector2((k - 0.5) * 0.5 * fv - 0.12 * fv * sp, 1.0).normalized(), wind * 0.8)
	var top := W(head + Vector2(-2.0, -21.0))
	hood_tip.step(top, dt, Vector2(-0.7 * fv, 0.55).normalized(), wind)
	charm.step(W(staff_tip - staff_dir * 12.0), dt, Vector2.DOWN, wind)

func _draw() -> void:
	var _p := Prof.t0()
	_draw_impl()
	Prof.add("WitchView", _p)

func _draw_impl() -> void:
	WitchArt.draw_solid(self)
