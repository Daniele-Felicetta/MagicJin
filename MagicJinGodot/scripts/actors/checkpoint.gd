class_name Checkpoint
extends Node2D
# Altare risvegliabile: salva il punto di rinascita e ripristina vita e mana.

var g: Game
var on := false
var t := randf() * 6.0
var light: PointLight2D
var glow: Node2D
var offer_t := -1.0            # dopo il risveglio l'altare offre i suoi doni

func setup(game: Game, feet: Vector2) -> void:
	g = game
	position = feet
	z_index = Cfg.Z_PROP
	light = PointLight2D.new()
	light.texture = U.light_tex()
	light.height = 130.0
	light.position = Vector2(0, -110)
	light.shadow_enabled = true
	light.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	light.color = Color(0.45, 0.5, 0.8)
	light.energy = 0.3
	light.texture_scale = 2.4
	add_child(light)
	glow = Node2D.new()
	glow.material = U.add_mat()
	glow.z_index = 1
	glow.draw.connect(_draw_glow)
	add_child(glow)

func tick(dt: float) -> void:
	t += dt
	var p := g.player
	if not on and not p.dead and absf(p.b.x - position.x) < 96.0 and absf(p.b.y - position.y) < 160.0:
		activate()
	if offer_t > 0.0:
		offer_t -= dt
		if offer_t <= 0.0 and not p.dead:
			if g.state == "play":
				g.offer_boons()
			else:
				offer_t = 0.15             # c'e' gia' un'altra scelta aperta
	if on:
		if randf() < dt * 14.0:
			Fx.I.add_l.spawn(position + Vector2(randf_range(-16, 16), -118), Vector2(randf_range(-30, 30), randf_range(-140, -50)), randf_range(0.6, 1.2), randf_range(6.0, 12.0), 2.0, Color(1.2, 0.8, 2.0, 0.9), Color(0.5, 0.3, 1.0, 0.0), 0.0, 0.0, 0, false)
		light.energy = 1.5 + 0.2 * sin(t * 9.0) + 0.1 * sin(t * 23.0)
	else:
		light.energy = 0.25 + 0.05 * sin(t * 3.0)
	Redraw.req(self)
	Redraw.req(glow)

func activate() -> void:
	on = true
	g.respawn_pos = position
	var p := g.player
	if g.run == null:
		p.hp = p.max_hp
	else:
		p.heal(2)                      # nella discesa l'altare cura solo in parte
	p.mana = p.max_mana
	Sfx.play("check")
	g.banner("Altare risvegliato", 2.4)
	offer_t = 1.1
	light.color = Color(0.68, 0.4, 1.0)
	light.texture_scale = 5.0
	Fx.I.pulse(position + Vector2(0, -90), 480.0, 0.8, Color(0.63, 0.35, 1.0), 1.8, true)
	Fx.I.burst(position + Vector2(0, -80), 34, {"speed": [80.0, 440.0], "life": [0.5, 1.1], "size": [6.0, 14.0], "colors": [Color(0.79, 0.65, 1.0), Color(0.54, 0.3, 1.0), Color.WHITE], "grav": -160.0, "drag": 1.5})

func _draw() -> void:
	var stone := Color(0.34, 0.31, 0.42)
	var dark := Color(0.17, 0.15, 0.24)
	var hi := Color(0.52, 0.49, 0.64)
	# base a gradini
	BoneArt.quad(self, Vector2(-52, 0), Vector2(52, 0), Vector2(44, -14), Vector2(-44, -14), dark)
	BoneArt.quad(self, Vector2(-44, -14), Vector2(44, -14), Vector2(34, -28), Vector2(-34, -28), stone)
	draw_line(Vector2(-44, -14), Vector2(44, -14), hi, 1.6)
	# colonna
	BoneArt.quad(self, Vector2(-17, -28), Vector2(17, -28), Vector2(13, -92), Vector2(-13, -92), stone)
	BoneArt.quad(self, Vector2(-17, -28), Vector2(-9, -28), Vector2(-6, -92), Vector2(-13, -92), dark)
	draw_line(Vector2(9, -30), Vector2(7, -90), hi, 1.4)
	# coppa del braciere
	BoneArt.quad(self, Vector2(-30, -98), Vector2(30, -98), Vector2(14, -86), Vector2(-14, -86), dark)
	BoneArt.quad(self, Vector2(-34, -108), Vector2(34, -108), Vector2(30, -98), Vector2(-30, -98), stone)
	draw_line(Vector2(-34, -108), Vector2(34, -108), hi, 2.0)
	# teschi decorativi ai lati
	BoneArt.skull(self, Vector2(-36, -24), 1.0, 0.0, 0.1)
	BoneArt.skull(self, Vector2(36, -24), -1.0, 0.0, -0.1)

func _draw_glow() -> void:
	var tex := U.glow_tex()
	# rune sul pavimento
	var a := 1.0 if on else 0.12
	var pulse := 0.8 + 0.2 * sin(t * 2.0)
	glow.draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 0.16))
	glow.draw_arc(Vector2.ZERO, 120.0, 0.0, TAU, 48, Color(0.6, 0.4, 1.5, 0.6 * a * pulse), 6.0)
	glow.draw_arc(Vector2.ZERO, 84.0, 0.0, TAU, 40, Color(0.7, 0.5, 1.6, 0.5 * a * pulse), 4.0)
	for i in 8:
		var an := TAU * float(i) / 8.0 + t * (0.4 if on else 0.0)
		glow.draw_line(Vector2.from_angle(an) * 84.0, Vector2.from_angle(an) * 120.0, Color(0.7, 0.5, 1.6, 0.5 * a), 3.0)
	glow.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# fiamma spettrale
	var fy := -108.0
	if on:
		for k in 3:
			var h := 70.0 - k * 18.0
			var w := 22.0 - k * 6.0
			var sw := sin(t * 11.0 + k * 1.3) * 4.0
			var col := Color(0.55, 0.25, 1.4, 0.7) if k == 0 else (Color(1.0, 0.65, 1.9, 0.85) if k == 1 else Color(2.6, 2.4, 3.0, 1.0))
			var pts := PackedVector2Array([Vector2(-w, fy), Vector2(-w * 0.7 + sw * 0.4, fy - h * 0.5), Vector2(sw, fy - h), Vector2(w * 0.7 + sw * 0.4, fy - h * 0.5), Vector2(w, fy)])
			for i in range(1, pts.size() - 1):
				BoneArt.tri(glow, pts[0], pts[i], pts[i + 1], col)
		var r := 90.0 * pulse
		glow.draw_texture_rect(tex, Rect2(-r, fy - 30.0 - r, r * 2.0, r * 2.0), false, Color(0.5, 0.25, 1.0, 0.4))
	else:
		glow.draw_texture_rect(tex, Rect2(-14, fy - 14, 28, 28), false, Color(0.3, 0.35, 0.6, 0.35 * pulse))
