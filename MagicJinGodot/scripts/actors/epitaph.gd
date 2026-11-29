class_name Epitaph
extends Node2D
# Lapide con epitaffio: un fuoco fatuo sopra la pietra invita ad avvicinarsi; il testo compare sullo schermo.

var g: Game
var text := ""
var t := randf() * 10.0
var glow: Node2D
var light: PointLight2D

func setup(game: Game, feet: Vector2, txt: String) -> void:
	g = game
	text = txt
	position = feet
	z_index = Cfg.Z_PROP + 1
	light = PointLight2D.new()
	light.texture = U.light_tex()
	light.color = Color(0.55, 0.85, 1.0)
	light.energy = 0.5
	light.texture_scale = 1.5
	light.height = 90.0
	light.shadow_enabled = false
	light.position = Vector2(0.0, -112.0)
	add_child(light)
	glow = Node2D.new()
	glow.material = U.add_mat()
	glow.z_index = 1
	glow.draw.connect(_draw_glow)
	add_child(glow)

func tick(dt: float) -> void:
	t += dt
	var near := absf(position.x - g.cam_pos.x) < 1500.0
	light.visible = near
	if near:
		light.energy = 0.45 + 0.12 * sin(t * 2.1)
		Redraw.req(glow)

func _draw() -> void:
	var pts := PackedVector2Array([Vector2(-27.0, 0.0), Vector2(27.0, 0.0), Vector2(27.0, -54.0)])
	for i in range(1, 12):
		var a := PI * float(i) / 12.0
		pts.append(Vector2(cos(a) * 27.0, -54.0 - sin(a) * 26.0))
	pts.append(Vector2(-27.0, -54.0))
	draw_colored_polygon(pts, Color(0.30, 0.32, 0.40))
	draw_polyline(pts, Color(0.5, 0.53, 0.64, 0.7), 2.0)
	# iscrizione: tre righe incise e una croce
	draw_line(Vector2(0.0, -64.0), Vector2(0.0, -44.0), Color(0.12, 0.13, 0.18), 3.0)
	draw_line(Vector2(-8.0, -57.0), Vector2(8.0, -57.0), Color(0.12, 0.13, 0.18), 3.0)
	for i in 3:
		draw_line(Vector2(-14.0, -32.0 + float(i) * 8.0), Vector2(14.0 - float(i) * 4.0, -32.0 + float(i) * 8.0), Color(0.14, 0.15, 0.2), 2.0)
	# crepa e muschio alla base
	draw_polyline(PackedVector2Array([Vector2(12.0, -78.0), Vector2(8.0, -66.0), Vector2(13.0, -58.0)]), Color(0.1, 0.1, 0.14), 1.6)
	draw_colored_polygon(PackedVector2Array([Vector2(-27.0, 0.0), Vector2(-27.0, -14.0), Vector2(-14.0, -9.0), Vector2(-4.0, 0.0)]), Color(0.18, 0.3, 0.2, 0.75))
	draw_colored_polygon(PackedVector2Array([Vector2(10.0, 0.0), Vector2(20.0, -8.0), Vector2(27.0, -4.0), Vector2(27.0, 0.0)]), Color(0.18, 0.3, 0.2, 0.7))

func _draw_glow() -> void:
	var tex := U.glow_tex()
	var bob := Vector2(sin(t * 1.3) * 5.0, -112.0 + sin(t * 2.0) * 6.0)
	var fl := 0.85 + 0.15 * sin(t * 9.0)
	glow.draw_texture_rect(tex, Rect2(bob.x - 34.0, bob.y - 34.0, 68.0, 68.0), false, Color(0.4, 0.8, 1.0, 0.35 * fl))
	glow.draw_texture_rect(tex, Rect2(bob.x - 12.0, bob.y - 12.0, 24.0, 24.0), false, Color(0.8, 1.6, 2.0, 0.9))
	glow.draw_texture_rect(tex, Rect2(bob.x - 4.5, bob.y - 4.5, 9.0, 9.0), false, Color(2.6, 3.0, 3.0, 1.0))
	for i in 3:
		var h := 14.0 + float(i) * 11.0
		var sw := sin(t * 3.0 + float(i) * 1.6) * 3.5
		glow.draw_texture_rect(tex, Rect2(bob.x + sw - 6.0, bob.y + h - 6.0, 12.0, 12.0), false, Color(0.5, 1.0, 1.5, 0.35 - float(i) * 0.09))
