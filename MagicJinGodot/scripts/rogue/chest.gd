class_name Chest
extends Interact
# Forziere: sempre ossa, spesso una reliquia, a volte un cuore. I reliquiari (stanze di sfida) fanno scegliere.

var fancy := false
var secret := false            # dietro un muro incrinato: bottino doppio e reliquia sicura
var open_k := 0.0
var since := 0.0

func _init_params(params: Dictionary) -> void:
	fancy = bool(params.get("fancy", false))
	secret = bool(params.get("hidden", false))
	light_col = Color(1.0, 0.72, 0.3) if fancy else Color(0.95, 0.7, 0.45)
	light_e = 1.15 if fancy else 0.7

func label() -> String:
	return "Apri il reliquiario" if fancy else "Apri il forziere"

func use() -> void:
	if used:
		return
	used = true
	var top := position + Vector2(0.0, -52.0)
	Sfx.play("clang", 0.55, 0.6)
	Sfx.play("relic" if fancy else "pick", 0.8, 0.8)
	Fx.I.shake(7.0 if fancy else 3.0, 0.18)
	Fx.I.pulse(top, 380.0 if fancy else 250.0, 0.5, light_col, 1.6, true)
	Fx.I.burst(top, 30 if fancy else 16, {"ang": -PI / 2.0, "spread": 1.8, "speed": [120.0, 540.0], "life": [0.4, 1.0], "size": [5.0, 11.0], "colors": [Color(1.0, 0.9, 0.55), light_col, Color.WHITE], "grav": 700.0})
	var ossa := randi_range(18, 34)
	if fancy or secret:
		ossa *= 2
	RunFx.drop_ossa(g, top, ossa)
	if randf() < 0.35:
		g.drop(top, false, true)
	if fancy:
		offer_t = 0.65
	elif secret or randf() < 0.45:
		offer_t = 0.5

func offer() -> void:
	if fancy:
		Choices.relic_choice(g, 2, "Il reliquiario")
	else:
		Items.give(g, Items.random(g, [50.0, 40.0, 6.0, 4.0]))

func tick(dt: float) -> void:
	super.tick(dt)
	if used:
		since += dt
		open_k = minf(1.0, open_k + dt * 4.0)
	elif randf() < dt * (7.0 if fancy else 1.6):
		var c := Color(2.2, 1.7, 0.6, 0.9)
		Fx.I.add_l.spawn(position + Vector2(randf_range(-36.0, 36.0), randf_range(-60.0, -8.0)), Vector2(0.0, randf_range(-40.0, -12.0)), 0.7, 3.5, 1.0, c, Color(c.r, c.g, c.b, 0.0), 0.0, 0.0, 0, false)

func _draw() -> void:
	var wood := Color(0.66, 0.6, 0.47) if fancy else Color(0.42, 0.26, 0.17)
	var dark := wood.darkened(0.5)
	var hi := wood.lightened(0.22)
	var band := Color(0.86, 0.66, 0.26) if fancy else Color(0.38, 0.38, 0.47)
	# coperchio alzato: sta dietro la cassa e mostra l'interno
	if open_k > 0.0:
		var lh := 30.0 * open_k
		BoneArt.quad(self, Vector2(-38, -34), Vector2(38, -34), Vector2(34, -34 - lh), Vector2(-34, -34 - lh), dark)
		BoneArt.quad(self, Vector2(-30, -37), Vector2(30, -37), Vector2(27, -31 - lh), Vector2(-27, -31 - lh), dark.darkened(0.35))
		draw_line(Vector2(-34, -34 - lh), Vector2(34, -34 - lh), band, 4.0)
	# cassa
	BoneArt.quad(self, Vector2(-42, 0), Vector2(42, 0), Vector2(40, -36), Vector2(-40, -36), dark)
	BoneArt.quad(self, Vector2(-37, -4), Vector2(37, -4), Vector2(36, -32), Vector2(-36, -32), wood)
	for x in [-19.0, 0.0, 19.0]:
		draw_line(Vector2(x, -4), Vector2(x, -32), dark, 2.0)
	for x in [-31.0, 31.0]:
		draw_rect(Rect2(x - 3.5, -36, 7, 36), band)
	draw_rect(Rect2(-42, -6, 84, 5), band)
	if open_k < 1.0:                               # coperchio chiuso a botte
		var k := 1.0 - open_k
		var top := PackedVector2Array([Vector2(-41, -36), Vector2(-38, -36 - 16 * k), Vector2(-24, -36 - 24 * k), Vector2(24, -36 - 24 * k), Vector2(38, -36 - 16 * k), Vector2(41, -36)])
		for i in range(1, top.size() - 1):
			BoneArt.tri(self, top[0], top[i], top[i + 1], wood)
		draw_polyline(top, dark, 3.0)
		draw_line(Vector2(-31, -36), Vector2(-28, -36 - 19 * k), band, 7.0)
		draw_line(Vector2(31, -36), Vector2(28, -36 - 19 * k), band, 7.0)
		draw_line(Vector2(-20, -36 - 20 * k), Vector2(20, -36 - 20 * k), hi, 2.0)
	draw_rect(Rect2(-43, -39, 86, 6), band)
	if not used:
		draw_rect(Rect2(-8, -44, 16, 17), band.lightened(0.1))
		draw_circle(Vector2(0, -37), 3.0, dark)
		draw_line(Vector2(0, -37), Vector2(0, -30), dark, 2.4)
	if fancy:
		BoneArt.skull(self, Vector2(0, -16), 1.0, 0.0, 0.0)

func _draw_glow() -> void:
	var p := 0.85 + 0.15 * sin(t * 3.0)
	if not used:
		halo(Vector2(0.0, -36.0), (84.0 if fancy else 50.0) * p, Color(light_col.r, light_col.g, light_col.b, 0.3 if fancy else 0.15))
		glow.draw_circle(Vector2(0.0, -37.0), 2.0, Color(2.2, 1.8, 0.8, p))
		return
	var k := open_k * clampf(1.0 - since * 0.35, 0.18, 1.0)
	var c0 := Color(light_col.r * 1.4, light_col.g * 1.3, light_col.b, 0.55 * k)
	var c1 := Color(c0.r, c0.g, c0.b, 0.0)
	glow.draw_primitive(PackedVector2Array([Vector2(-34, -36), Vector2(34, -36), Vector2(60, -150), Vector2(-60, -150)]), PackedColorArray([c0, c0, c1, c1]), HudArt._uv4)
	halo(Vector2(0.0, -36.0), 60.0, Color(light_col.r, light_col.g, light_col.b, 0.5 * k))
