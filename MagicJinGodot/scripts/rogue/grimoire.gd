class_name Grimoire
extends Interact
# Il leggio col grimorio: si impara un arcano nuovo o si potenzia quello che si ha.

func _init_params(_params: Dictionary) -> void:
	light_col = Color(0.62, 0.45, 1.0)
	light_e = 1.25

func label() -> String:
	return "Apri il grimorio"

func info() -> String:
	return "Impara un arcano (Q) o potenzia il tuo."

func use() -> void:
	if used:
		return
	used = true
	offer_t = 0.55
	var top := position + Vector2(0.0, -112.0)
	Sfx.play("whisper", 1.0, 0.8)
	Sfx.play("arcane", 0.5, 0.7)
	Fx.I.pulse(top, 460.0, 0.7, light_col, 1.8, true)
	Fx.I.burst(top, 32, {"speed": [60.0, 380.0], "life": [0.5, 1.2], "size": [5.0, 12.0], "colors": [Color(0.85, 0.7, 1.0), Color(0.55, 0.35, 1.0), Color.WHITE], "grav": -200.0, "drag": 1.6})

func offer() -> void:
	Choices.arcano_choice(g)

func tick(dt: float) -> void:
	super.tick(dt)
	if not used and randf() < dt * 9.0:
		var c := Color(1.3, 0.9, 2.4, 0.9)
		Fx.I.add_l.spawn(position + Vector2(randf_range(-34.0, 34.0), -108.0), Vector2(randf_range(-18.0, 18.0), randf_range(-110.0, -40.0)), randf_range(0.6, 1.2), 4.0, 1.0, c, Color(0.5, 0.3, 1.0, 0.0), 0.0, 0.0, 0, false)

func _draw() -> void:
	var wood := Color(0.28, 0.18, 0.16)
	var dark := wood.darkened(0.5)
	var stone := Color(0.34, 0.31, 0.42)
	BoneArt.quad(self, Vector2(-44, 0), Vector2(44, 0), Vector2(36, -16), Vector2(-36, -16), stone.darkened(0.4))
	BoneArt.quad(self, Vector2(-9, -16), Vector2(9, -16), Vector2(7, -86), Vector2(-7, -86), wood)
	BoneArt.quad(self, Vector2(-9, -16), Vector2(-3, -16), Vector2(-2, -86), Vector2(-7, -86), dark)
	BoneArt.quad(self, Vector2(-46, -86), Vector2(46, -86), Vector2(42, -96), Vector2(-42, -96), wood)
	var leather := Color(0.24, 0.08, 0.28)
	if used:                                      # richiuso sul leggio
		BoneArt.quad(self, Vector2(-30, -96), Vector2(30, -96), Vector2(30, -108), Vector2(-30, -108), leather)
		draw_line(Vector2(-27, -102), Vector2(27, -102), Color(0.75, 0.68, 0.55), 3.0)
		return
	BoneArt.quad(self, Vector2(-50, -96), Vector2(0, -92), Vector2(0, -100), Vector2(-52, -116), leather)
	BoneArt.quad(self, Vector2(50, -96), Vector2(0, -92), Vector2(0, -100), Vector2(52, -116), leather)

func _draw_unlit() -> void:
	if used:
		return
	var page := Color(0.82, 0.76, 0.62)
	var ink := Color(0.3, 0.16, 0.45)
	BoneArt.quad(unlit, Vector2(-45, -101), Vector2(-1, -96), Vector2(-2, -113), Vector2(-46, -119), page)
	BoneArt.quad(unlit, Vector2(45, -101), Vector2(1, -96), Vector2(2, -113), Vector2(46, -119), page.darkened(0.08))
	for i in 3:
		var k := float(i) * 4.4
		unlit.draw_line(Vector2(-40, -114.5 + k), Vector2(-8, -109.5 + k), ink, 1.4)
		unlit.draw_line(Vector2(8, -109.5 + k), Vector2(40, -114.5 + k), ink, 1.4)

func _draw_glow() -> void:
	if used:
		halo(Vector2(0.0, -104.0), 40.0, Color(0.4, 0.25, 0.8, 0.25))
		return
	var p := 0.85 + 0.15 * sin(t * 2.6)
	halo(Vector2(0.0, -112.0), 96.0 * p, Color(0.5, 0.3, 1.0, 0.34))
	for i in 5:                                   # rune che girano sopra le pagine
		var a := t * 0.9 + float(i) * TAU / 5.0
		var c := Vector2(cos(a) * 54.0, -150.0 + sin(a) * 14.0 + sin(t * 2.0 + float(i)) * 4.0)
		var d := Vector2.from_angle(a * 2.3 + float(i)) * 7.0
		var col := Color(1.2, 0.85, 2.4, 0.55 + 0.4 * sin(a))
		glow.draw_line(c - d, c + d, col, 2.0)
		glow.draw_line(c - d.orthogonal() * 0.7, c + d * 0.2, col, 2.0)
