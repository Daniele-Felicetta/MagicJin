class_name Fountain
extends Interact
# La Fonte Nera: si beve una volta sola, tre cuori e tutta l'anima.

var drip := 0.0

func _init_params(_params: Dictionary) -> void:
	light_col = Color(0.35, 0.9, 0.8)
	light_e = 1.1
	reach = 110.0

func label() -> String:
	return "Bevi alla Fonte Nera"

func info() -> String:
	return "Tre cuori e tutta l'anima, una volta sola."

func use() -> void:
	if used:
		return
	var p := g.player
	if p.hp >= p.max_hp and p.mana >= p.max_mana - 0.5:
		g.hud_note("Non hai sete", 1.4)
		return
	used = true
	p.heal(3)
	p.mana = p.max_mana
	Sfx.play("check", 0.9, 0.75)
	Sfx.play("soul", 0.6, 0.8)
	g.hud_note("L'acqua nera ti rimette in piedi", 2.2)
	Fx.I.pulse(position + Vector2(0.0, -70.0), 520.0, 0.9, light_col, 1.7, true)
	Fx.I.burst(p.mid(), 30, {"speed": [60.0, 360.0], "life": [0.5, 1.2], "size": [5.0, 12.0], "colors": [Color(0.7, 1.0, 0.92), Color(0.3, 0.85, 0.75), Color.WHITE], "grav": -220.0, "drag": 1.5})

func tick(dt: float) -> void:
	super.tick(dt)
	if used:
		return
	drip += dt * 22.0
	while drip >= 1.0:
		drip -= 1.0
		var c := Color(0.6, 1.8, 1.6, 0.8)
		Fx.I.add_l.spawn(position + Vector2(randf_range(-3.0, 3.0), -118.0), Vector2(randf_range(-22.0, 22.0), randf_range(0.0, 60.0)), 0.4, 3.2, 1.6, c, Color(0.2, 0.8, 0.7, 0.0), 0.0, 900.0, 0, false)

func _draw() -> void:
	var stone := Color(0.3, 0.3, 0.4)
	var dark := stone.darkened(0.5)
	var hi := stone.lightened(0.28)
	# dietro: la stele col teschio che versa l'acqua
	BoneArt.quad(self, Vector2(-26, -40), Vector2(26, -40), Vector2(20, -150), Vector2(-20, -150), dark)
	BoneArt.tri(self, Vector2(-20, -150), Vector2(20, -150), Vector2(0, -172), dark)
	draw_line(Vector2(20, -150), Vector2(26, -40), hi, 1.6)
	BoneArt.skull(self, Vector2(0, -130), 1.0, 0.7, 0.0)
	# vasca
	BoneArt.quad(self, Vector2(-30, 0), Vector2(30, 0), Vector2(22, -22), Vector2(-22, -22), dark)
	BoneArt.quad(self, Vector2(-22, -20), Vector2(22, -20), Vector2(70, -52), Vector2(-70, -52), stone)
	BoneArt.quad(self, Vector2(-78, -52), Vector2(78, -52), Vector2(76, -62), Vector2(-76, -62), stone.lightened(0.08))
	draw_line(Vector2(-76, -62), Vector2(76, -62), hi, 2.0)
	for x in [-44.0, -16.0, 16.0, 44.0]:
		draw_line(Vector2(x, -50), Vector2(x * 0.5, -26), dark, 2.0)

func _draw_glow() -> void:
	var p := 0.85 + 0.15 * sin(t * 2.2)
	if used:
		halo(Vector2(0.0, -60.0), 44.0, Color(0.15, 0.4, 0.38, 0.25))
		return
	glow.draw_set_transform(Vector2(0.0, -61.0), 0.0, Vector2(1.0, 0.16))
	glow.draw_circle(Vector2.ZERO, 68.0, Color(0.1, 0.55, 0.5, 0.55))
	for i in 3:
		var k := fmod(t * 0.7 + float(i) / 3.0, 1.0)
		glow.draw_arc(Vector2.ZERO, 12.0 + 54.0 * k, 0.0, TAU, 32, Color(0.6, 1.8, 1.6, 0.8 * (1.0 - k)), 5.0)
	glow.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var sway := sin(t * 9.0) * 1.5
	glow.draw_line(Vector2(0, -120), Vector2(sway, -63), Color(0.3, 1.1, 1.0, 0.6), 5.0)
	glow.draw_line(Vector2(0, -120), Vector2(sway, -63), Color(1.4, 2.2, 2.0, 0.7), 1.6)
	halo(Vector2(0.0, -64.0), 100.0 * p, Color(0.2, 0.9, 0.8, 0.28))
	halo(Vector2(0.0, -126.0), 22.0, Color(0.4, 1.6, 1.4, 0.6))
