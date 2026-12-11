class_name Pickup
extends Node2D
# Raccolta: anima viola (mana), cuore pulsante (vita), reliquia e, nella discesa, monete d'ossa.

var g: Game
var kind := "mana"
var value := 1             # ossa: quante
var vel := Vector2.ZERO
var t := randf() * 6.0
var age := 0.0
var dead := false
var light: PointLight2D
var glow: Node2D

func setup(game: Game, k: String, pos: Vector2, still: bool) -> void:
	g = game
	kind = k
	position = pos
	if not still:
		vel = Vector2(randf_range(-200, 200), randf_range(-480, -200))
	z_index = Cfg.Z_PROP
	if kind != "ossa":                     # le monete sono tante: solo bagliore, niente luci
		light = PointLight2D.new()
		light.texture = U.light_tex()
		light.height = 110.0
		light.texture_scale = 1.7
		light.energy = 0.85
		light.color = Color(1.0, 0.25, 0.38) if kind == "hp" else Color(0.65, 0.45, 1.0)
		if kind == "relic":
			light.color = Color(0.5, 1.0, 0.8)
			light.texture_scale = 2.6
			light.energy = 1.1
		add_child(light)
	glow = Node2D.new()
	glow.material = U.add_mat()
	glow.z_index = 1
	glow.draw.connect(_draw_glow)
	add_child(glow)

func tick(dt: float) -> void:
	t += dt
	age += dt
	position += vel * dt
	vel *= maxf(0.0, 1.0 - 3.0 * dt)
	var p := g.player
	if not p.dead:
		var d := p.mid() - position
		var dist := maxf(d.length(), 1.0)
		if kind == "relic":
			if dist < 60.0:
				_collect()
				return
		elif kind == "ossa":
			if age > 0.45 and dist < 380.0:
				position += d / dist * ((380.0 - dist) * 3.2 + 260.0) * dt
			elif age < 6.0 and not g.level.solid_px(position.x, position.y + 14.0):
				position.y += 140.0 * dt                    # ricadono piano verso terra
			if age > 0.3 and dist < 44.0:
				_collect()
				return
		else:
			var need := p.hp < p.max_hp if kind == "hp" else p.mana < p.max_mana - 0.5
			if need and age > 0.35 and dist < 240.0:
				var s := (240.0 - dist) * 4.0 + 160.0
				position += d / dist * s * dt
			if need and dist < 40.0:
				_collect()
				return
	if kind != "ossa" and randf() < dt * (10.0 if kind == "relic" else 6.0):
		var c := Color(1.6, 0.4, 0.6, 0.8) if kind == "hp" else (Color(0.6, 2.0, 1.5, 0.9) if kind == "relic" else Color(1.2, 0.8, 2.0, 0.8))
		Fx.I.add_l.spawn(position + Vector2(randf_range(-12, 12), randf_range(-12, 12)), Vector2(0, randf_range(-56, -16)), 0.6, 5.0, 1.5, c, Color(c.r, c.g, c.b, 0.0), 0.0, 0.0, 0, false)
	if light != null:
		light.energy = 0.75 + 0.15 * sin(t * 5.0)
	Redraw.req(self)
	Redraw.req(glow)

func _collect() -> void:
	dead = true
	var p := g.player
	if kind == "ossa":
		if g.run != null:
			g.run.add_ossa(value)
		Sfx.play("pick", 0.35, 1.7)
		Fx.I.burst(position, 4, {"speed": [60.0, 200.0], "life": [0.15, 0.35], "size": [4.0, 8.0], "colors": [Color(1.0, 0.92, 0.65), Color(0.95, 0.8, 0.45)]})
		return
	g.score += 10
	if kind == "relic":
		g.relics += 1
		g.score += 90
		Sfx.play("relic")
		g.banner("Reliquia  %d / %d" % [g.relics, g.relics_total], 2.4)
		Fx.I.flash(Color(0.6, 1.0, 0.85), 0.25)
		Fx.I.shake(6.0, 0.2)
	else:
		Sfx.play("pick")
	if kind == "hp":
		p.heal(1)
		g.hud_note("+1 vita")
	elif kind == "mana":
		p.add_mana(30.0)
	var cols := [Color(1.0, 0.62, 0.7), Color(1.0, 0.3, 0.43)] if kind == "hp" else [Color(0.89, 0.85, 1.0), Color(0.6, 0.48, 1.0)]
	if kind == "relic":
		cols = [Color(0.8, 1.0, 0.95), Color(0.4, 1.0, 0.8)]
		Fx.I.burst(position, 30, {"speed": [120.0, 620.0], "life": [0.4, 1.0], "size": [6.0, 14.0], "colors": cols, "drag": 1.6})
	Fx.I.burst(position, 12, {"speed": [80.0, 320.0], "life": [0.2, 0.5], "size": [5.0, 10.0], "colors": cols})
	Fx.I.pulse(position, 160.0, 0.25, cols[1], 0.9)

func _heart_pts(scl: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * float(i) / 28.0
		var x := 16.0 * pow(sin(a), 3.0)
		var y := -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))
		pts.append(Vector2(x, y) * scl)
	return pts

func _draw_relic() -> void:
	# gemma sfaccettata che gira lentamente (la larghezza oscilla come una rotazione)
	var bob := Vector2(0.0, sin(t * 2.4) * 5.0)
	var sx := cos(t * 1.7)
	var w := 17.0 * (0.35 + 0.65 * absf(sx))
	var top := bob + Vector2(0.0, -30.0)
	var bot := bob + Vector2(0.0, 22.0)
	var mid := bob + Vector2(0.0, -6.0)
	var l := mid + Vector2(-w, 0.0)
	var r := mid + Vector2(w, 0.0)
	var shade := 0.5 + 0.5 * sx
	BoneArt.tri(self, top, l, mid + Vector2(0.0, 0.0), Color(0.5, 0.95, 0.8).lerp(Color(0.2, 0.6, 0.55), shade))
	BoneArt.tri(self, top, mid, r, Color(0.7, 1.0, 0.9).lerp(Color(0.3, 0.75, 0.65), 1.0 - shade))
	BoneArt.tri(self, l, bot, mid, Color(0.18, 0.5, 0.5).lerp(Color(0.3, 0.7, 0.62), 1.0 - shade))
	BoneArt.tri(self, mid, bot, r, Color(0.25, 0.62, 0.58).lerp(Color(0.14, 0.42, 0.44), 1.0 - shade))
	draw_polyline(PackedVector2Array([top, l, bot, r, top]), Color(0.9, 1.0, 0.96, 0.9), 1.6)
	draw_line(top, bot, Color(0.9, 1.0, 0.96, 0.45), 1.2)

func _draw() -> void:
	if kind == "relic":
		_draw_relic()
		return
	if kind == "ossa":                     # moneta d'osso che gira
		var w := 9.0 * (0.3 + 0.7 * absf(sin(t * 4.0)))
		draw_set_transform(Vector2(0.0, sin(t * 3.0) * 3.0), 0.0, Vector2(w / 9.0, 1.0))
		draw_circle(Vector2.ZERO, 9.0, Color(0.55, 0.46, 0.3))
		draw_circle(Vector2.ZERO, 7.0, Color(0.95, 0.88, 0.66))
		draw_circle(Vector2(-2.4, -1.0), 1.8, Color(0.3, 0.22, 0.12))
		draw_circle(Vector2(2.4, -1.0), 1.8, Color(0.3, 0.22, 0.12))
		draw_line(Vector2(-3.0, 3.5), Vector2(3.0, 3.5), Color(0.3, 0.22, 0.12), 1.4)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if kind != "hp":
		return
	var beat := pow(maxf(0.0, sin(t * 7.0)), 3.0)
	var scl := 0.95 + 0.18 * beat
	var bob := Vector2(0, sin(t * 3.0) * 4.0)
	draw_set_transform(bob, 0.0, Vector2.ONE)
	var pts := _heart_pts(scl)
	for i in pts.size():
		BoneArt.tri(self, Vector2.ZERO, pts[i], pts[(i + 1) % pts.size()], Color(0.62, 0.05, 0.12))
	var inner := _heart_pts(scl * 0.62)
	for i in inner.size():
		BoneArt.tri(self, Vector2(0, -2), inner[i] + Vector2(-2, -3), inner[(i + 1) % inner.size()] + Vector2(-2, -3), Color(0.82, 0.12, 0.2))
	draw_circle(Vector2(-6, -8) * scl, 3.2 * scl, Color(1.0, 0.7, 0.75, 0.9))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.25, 0.01, 0.04), 1.6)
	draw_line(Vector2(5, -14) * scl, Vector2(9, -22) * scl, Color(0.4, 0.04, 0.08), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_glow() -> void:
	var tex := U.glow_tex()
	var bob := Vector2(0, sin(t * 3.0) * 4.0)
	if kind == "relic":
		var pr := 0.85 + 0.15 * sin(t * 4.0)
		var rb := Vector2(0.0, sin(t * 2.4) * 5.0 - 6.0)
		glow.draw_texture_rect(tex, Rect2(rb.x - 90.0 * pr, rb.y - 90.0 * pr, 180.0 * pr, 180.0 * pr), false, Color(0.2, 1.0, 0.75, 0.3))
		glow.draw_texture_rect(tex, Rect2(rb.x - 36.0, rb.y - 36.0, 72.0, 72.0), false, Color(0.5, 2.0, 1.6, 0.7))
		# lampi a croce che ruotano piano
		for i in 2:
			var a := t * 0.8 + float(i) * PI * 0.5
			var d := Vector2.from_angle(a) * 46.0 * pr
			glow.draw_line(rb - d, rb + d, Color(0.7, 2.2, 1.8, 0.55), 2.0)
	elif kind == "ossa":
		var gy := sin(t * 3.0) * 3.0
		glow.draw_texture_rect(tex, Rect2(-22.0, gy - 22.0, 44.0, 44.0), false, Color(1.0, 0.8, 0.35, 0.5))
	elif kind == "hp":
		var beat := pow(maxf(0.0, sin(t * 7.0)), 3.0)
		var r := 40.0 + beat * 14.0
		glow.draw_texture_rect(tex, Rect2(bob.x - r, bob.y - r, r * 2.0, r * 2.0), false, Color(1.0, 0.15, 0.3, 0.55))
	else:
		var fl := 0.9 + 0.1 * sin(t * 11.0)
		var r := 30.0 * fl
		glow.draw_texture_rect(tex, Rect2(bob.x - r * 1.8, bob.y - r * 1.8, r * 3.6, r * 3.6), false, Color(0.5, 0.3, 1.0, 0.45))
		glow.draw_texture_rect(tex, Rect2(bob.x - r, bob.y - r, r * 2.0, r * 2.0), false, Color(1.1, 0.8, 2.0, 0.9))
		glow.draw_texture_rect(tex, Rect2(bob.x - r * 0.4, bob.y - r * 0.4, r * 0.8, r * 0.8), false, Color(2.5, 2.4, 3.0, 1.0))
		# coda di fiamma
		for i in 3:
			var h := 22.0 + i * 12.0
			var sw := sin(t * 7.0 + i * 1.7) * 5.0
			glow.draw_texture_rect(tex, Rect2(bob.x + sw - 9, bob.y - h - 9, 18, 18), false, Color(0.9, 0.6, 1.8, 0.5 - i * 0.12))
