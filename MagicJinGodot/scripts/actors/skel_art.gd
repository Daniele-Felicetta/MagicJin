class_name SkelArt
extends RefCounted
# Disegno degli scheletri: ossa, gabbia toracica, cranio, armi, scudo, corona.

const STEEL := Color(0.52, 0.53, 0.62)
const STEEL_HI := Color(0.84, 0.87, 0.96)
const RUST := Color(0.42, 0.22, 0.12)
const WOODC := Color(0.30, 0.20, 0.30)
const IRON := Color(0.50, 0.46, 0.60)
const GOLD := Color(0.86, 0.68, 0.24)

static func _b(v: SkelView, a: Vector2, b: Vector2, w: float, fl: float, col: Color = BoneArt.BONE) -> void:
	BoneArt.bone(v, v.Lc(a), v.Lc(b), w * v.s, fl, col)

static func draw(v: SkelView) -> void:
	var fl := clampf(v.e.flash / 0.1, 0.0, 1.0)
	var sh_col := BoneArt.BONE.darkened(0.28)
	var f := v.fv
	# braccio e gamba posteriori (più scuri)
	_b(v, v.sh_b, v.elb_b, 4.0, fl, sh_col)
	_b(v, v.elb_b, v.hand_b, 3.4, fl, sh_col)
	_b(v, v.pelvis + Vector2(-3, 2), v.knee_b, 5.0, fl, sh_col)
	_b(v, v.knee_b, v.foot_b, 4.2, fl, sh_col)
	BoneArt.foot(v, v.Lc(v.foot_b), f * v.s, fl)
	if v.kind == "shield" or v.kind == "warrior" or v.kind == "king":
		_back_weapon(v, fl)
	if v.kind == "digger":
		DiggerArt.back(v, fl)
	# colonna, gabbia e bacino
	BoneArt.ribcage(v, v.Lc(v.chest + Vector2(0, -2)), v.Lc(v.pelvis + Vector2(0, -6)), f, fl)
	BoneArt.pelvis(v, v.Lc(v.pelvis), f * v.s, fl)
	var o := v.e.position
	for i in 2:
		BoneArt.rag(v, v.rags[i], o, (9.0 + i * 2.0) * v.s, v.rag_col)
	if v.kind == "rifle":
		SkelRifleArt.belts(v, fl)
	# gamba anteriore
	_b(v, v.pelvis + Vector2(3, 2), v.knee_f, 5.4, fl)
	_b(v, v.knee_f, v.foot_f, 4.4, fl)
	BoneArt.foot(v, v.Lc(v.foot_f), f * v.s, fl)
	# cranio e accessori
	var sk := v.Lc(v.skull)
	var eye_hole := Color(0.02, 0.02, 0.03)
	BoneArt.skull(v, sk, f * v.s, v.jaw, v.head_tilt, fl, eye_hole)
	if v.kind == "shield":
		_helmet(v, sk, f, fl)
	elif v.kind == "king":
		_crown(v, sk, f)
	elif v.kind == "rifle":
		SkelRifleArt.hat(v, sk, fl)
	elif v.kind == "digger":
		DiggerArt.hat(v, sk, fl)
	# braccio anteriore e arma
	_b(v, v.sh_f, v.elb_f, 4.4, fl)
	_b(v, v.elb_f, v.hand_f, 3.8, fl)
	_front_weapon(v, fl)
	BoneArt.rag(v, v.rags[2], o, 10.0 * v.s, v.rag_col.lightened(0.05))
	if v.kind == "king":
		_pauldron(v, fl)
	elif v.kind == "digger":
		DiggerArt.front(v, fl)

static func _blade(v: SkelView, base: Vector2, dir: Vector2, length: float, width: float, fl: float, rusty: bool = true) -> void:
	var n := dir.orthogonal()
	var tip := base + dir * length
	var c := BoneArt.tint(STEEL, fl)
	BoneArt.quad(v, base + n * width, base - n * width, tip - n * width * 0.7 + dir * -length * 0.18, tip + n * width * 0.7 + dir * -length * 0.18, c)
	BoneArt.tri(v, tip - n * width * 0.7 - dir * length * 0.18, tip + n * width * 0.7 - dir * length * 0.18, tip, c)
	v.draw_line(base + n * width * 0.45, tip - dir * length * 0.1, BoneArt.tint(STEEL_HI, fl), 1.2 * v.s)
	if rusty:
		v.draw_line(base + dir * length * 0.35 - n * width * 0.7, base + dir * length * 0.55 - n * width * 0.3, RUST, 2.4 * v.s)
		v.draw_line(base + dir * length * 0.7 + n * width * 0.6, base + dir * length * 0.82 + n * width * 0.2, RUST, 2.0 * v.s)
	# guardia e impugnatura
	v.draw_line(base + n * width * 2.2, base - n * width * 2.2, BoneArt.tint(IRON, fl), 2.4 * v.s)
	v.draw_line(base, base - dir * 9.0 * v.s, Color(0.25, 0.16, 0.1), 3.0 * v.s)

static func _front_weapon(v: SkelView, fl: float) -> void:
	var h := v.Lc(v.hand_f)
	var d := Vector2(v.weapon_dir.x * v.fv, v.weapon_dir.y).normalized()
	match v.kind:
		"warrior":
			_blade(v, h, d, 70.0 * v.s, 3.4 * v.s, fl)
			BoneArt.hand(v, h, d, 0.6, fl)
		"king":
			_blade(v, h, d, 74.0 * v.s, 4.2 * v.s, fl)
			BoneArt.hand(v, h, d, 0.6, fl)
		"archer":
			_bow(v, h, d, fl)
		"rifle":
			SkelRifleArt.musket(v, fl)
		"bomber":
			BomberArt.keg(v, fl)
		"digger":
			DiggerArt.shovel(v, h, d, fl)
		_:
			_shield(v, h, fl)

static func _back_weapon(v: SkelView, fl: float) -> void:
	if v.kind != "shield":
		return
	var h := v.Lc(v.hand_b)
	var d := Vector2(v.weapon_dir.x * v.fv, v.weapon_dir.y).normalized()
	var n := d.orthogonal()
	var tip := h + d * 34.0 * v.s
	v.draw_line(h - d * 6.0 * v.s, tip, Color(0.3, 0.2, 0.12), 3.0 * v.s)
	var hd := BoneArt.tint(STEEL, fl)
	BoneArt.quad(v, tip - n * 3.0 * v.s, tip + n * 3.0 * v.s, tip + n * 11.0 * v.s + d * 8.0 * v.s, tip - n * 11.0 * v.s + d * 8.0 * v.s, hd)
	v.draw_line(tip + n * 11.0 * v.s + d * 8.0 * v.s, tip - n * 11.0 * v.s + d * 8.0 * v.s, BoneArt.tint(STEEL_HI, fl), 1.4 * v.s)
	BoneArt.hand(v, h, d, 0.5, fl)

static func _bow(v: SkelView, grip: Vector2, d: Vector2, fl: float) -> void:
	var n := d.orthogonal()
	var c := grip - d * 8.0 * v.s
	var pts := PackedVector2Array()
	for k in 9:
		var t := -1.2 + 2.4 * float(k) / 8.0
		pts.append(c + (d * cos(t) + n * sin(t)) * 24.0 * v.s)
	v.draw_polyline(pts, Color(0.35, 0.24, 0.14), 3.0 * v.s)
	v.draw_polyline(pts, Color(0.55, 0.4, 0.26), 1.0 * v.s)
	var pull := v.bow_pull * v.s
	var hb := v.Lc(v.hand_b)
	var string_mid := pts[4] - d * pull
	if v.bow_pull > 0.5:
		string_mid = hb
	v.draw_line(pts[0], string_mid, Color(0.85, 0.82, 0.9), 1.0)
	v.draw_line(pts[8], string_mid, Color(0.85, 0.82, 0.9), 1.0)
	if v.e.pose_state() == "windup":
		var tip := string_mid + d * 38.0 * v.s
		v.draw_line(string_mid, tip, Color(0.72, 0.66, 0.5), 2.0 * v.s)
		BoneArt.tri(v, tip + d * 8.0 * v.s, tip + n * 3.0 * v.s, tip - n * 3.0 * v.s, STEEL)
	BoneArt.hand(v, grip, d, 0.5, fl)
	BoneArt.hand(v, hb, d, 0.4, fl)

static func _shield(v: SkelView, h: Vector2, fl: float) -> void:
	var f := v.fv
	var flash_s := v.e.flash_shield > 0.0
	var wood := Color.WHITE if flash_s else WOODC
	var rim := Color.WHITE if flash_s else IRON
	var c := h + Vector2(7.0 * f * v.s, -2.0 * v.s)
	v.draw_colored_polygon(WitchArt.ellipse(c, 11.0 * v.s, 27.0 * v.s, 20), wood)
	v.draw_polyline(WitchArt.ellipse(c, 11.0 * v.s, 27.0 * v.s, 24), rim, 3.0 * v.s)
	v.draw_line(c + Vector2(0, -26.0 * v.s), c + Vector2(0, 26.0 * v.s), Color(0.12, 0.08, 0.14), 2.0 * v.s)
	v.draw_circle(c, 5.0 * v.s, rim)
	v.draw_circle(c, 3.0 * v.s, Color(0.4, 0.2, 0.7))
	BoneArt.hand(v, h, Vector2(f, 0), 0.5, fl)

static func _helmet(v: SkelView, sk: Vector2, f: float, fl: float) -> void:
	var s := v.s
	var col := BoneArt.tint(Color(0.42, 0.42, 0.52), fl)
	var pts := PackedVector2Array()
	for i in 12:
		var a := PI + PI * float(i) / 11.0
		pts.append(sk + Vector2(cos(a) * 12.5 * f * s, sin(a) * 12.0 * s - 2.0 * s))
	pts.append(sk + Vector2(12.5 * f * s, -1.0 * s))
	pts.append(sk + Vector2(-12.5 * f * s, -1.0 * s))
	v.draw_colored_polygon(pts, col)
	v.draw_line(sk + Vector2(-12.5 * f * s, -1.5 * s), sk + Vector2(12.5 * f * s, -1.5 * s), BoneArt.tint(Color(0.2, 0.2, 0.28), fl), 3.0 * s)
	BoneArt.tri(v, sk + Vector2(-2.0 * f * s, -13.0 * s), sk + Vector2(2.0 * f * s, -13.0 * s), sk + Vector2(0, -22.0 * s), col)

static func _crown(v: SkelView, sk: Vector2, f: float) -> void:
	var s := v.s
	var base := sk + Vector2(0, -9.0 * s)
	var pts := PackedVector2Array()
	pts.append(base + Vector2(-11 * s, 0))
	for i in 5:
		var x := -11.0 + i * 5.5
		pts.append(base + Vector2(x * s, -3.0 * s))
		pts.append(base + Vector2((x + 2.75) * s, -(10.0 + (i % 2) * 4.0) * s))
	pts.append(base + Vector2(11 * s, -3.0 * s))
	pts.append(base + Vector2(11 * s, 2.0 * s))
	pts.append(base + Vector2(-11 * s, 2.0 * s))
	for i in range(1, pts.size() - 1):
		BoneArt.tri(v, pts[0], pts[i], pts[i + 1], GOLD)
	v.draw_line(base + Vector2(-11 * s, 0), base + Vector2(11 * s, 0), GOLD.darkened(0.4), 1.5 * s)

static func _pauldron(v: SkelView, fl: float) -> void:
	var c := v.Lc(v.sh_f + Vector2(1.0, -1.0))
	v.draw_circle(c, 11.0 * v.s, BoneArt.tint(Color(0.14, 0.12, 0.2), fl))
	v.draw_arc(c, 11.0 * v.s, PI, TAU, 14, GOLD, 2.0 * v.s)
	BoneArt.tri(v, c + Vector2(-4, -8) * v.s, c + Vector2(4, -8) * v.s, c + Vector2(0, -18) * v.s, BoneArt.tint(Color(0.2, 0.18, 0.28), fl))
