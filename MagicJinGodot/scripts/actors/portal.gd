class_name Portal
extends Node2D
# Portale dell'uscita: si apre quando il Re delle Ossa è sconfitto (nella discesa, in fondo a ogni livello).

var g: Game
var active := false
var grow := 0.0
var t := 0.0
var light: PointLight2D

# portale gia' spalancato (uscita dei livelli del dungeon)
func open_now() -> void:
	active = true
	grow = 1.0

func setup(game: Game, feet: Vector2) -> void:
	g = game
	position = feet
	z_index = Cfg.Z_PROP
	material = U.add_mat()
	light = PointLight2D.new()
	light.texture = U.light_tex()
	light.height = 150.0
	light.position = Vector2(0, -110)
	light.color = Color(0.65, 0.4, 1.0)
	light.energy = 0.0
	light.texture_scale = 6.0
	add_child(light)

func tick(dt: float) -> void:
	t += dt
	if not active:
		return
	grow = minf(1.0, grow + dt * 0.7)
	light.energy = 1.8 * grow * (0.92 + 0.08 * sin(t * 8.0))
	if randf() < dt * 40.0:
		var a := randf() * TAU
		var r := randf_range(64.0, 136.0) * grow
		var c := Color(1.4, 1.0, 2.2, 0.9) if randf() < 0.5 else Color(0.7, 0.4, 1.6, 0.9)
		Fx.I.add_l.spawn(position + Vector2(cos(a) * r * 0.6, -110.0 + sin(a) * r), Vector2(-cos(a) * 120.0, -sin(a) * 160.0), 0.5, 8.0, 2.0, c, Color(c.r, c.g, c.b, 0.0), 0.0, 0.0, 0, false)
	var p := g.player
	if grow > 0.7 and not p.dead and Rect2(position.x - 40.0, position.y - 176.0, 80.0, 176.0).intersects(p.rect()):
		g.portal_entered()
	Redraw.req(self)

func _draw() -> void:
	if grow <= 0.0:
		return
	var s := grow
	var tex := U.glow_tex()
	var c := Vector2(0, -110)
	draw_set_transform(c, 0.0, Vector2(0.55, 1.0))
	draw_texture_rect(tex, Rect2(-104 * s, -104 * s, 208 * s, 208 * s), false, Color(0.45, 0.2, 1.0, 0.8))
	draw_texture_rect(tex, Rect2(-60 * s, -60 * s, 120 * s, 120 * s), false, Color(1.2, 0.8, 2.2, 0.9))
	draw_set_transform(c, 0.0, Vector2.ONE)
	for i in 6:
		var col := Color(1.6, 1.1, 2.4, 0.9) if i % 2 == 1 else Color(0.8, 0.45, 1.8, 0.9)
		draw_set_transform(c, 0.0, Vector2((52.0 - i * 8.0) * s, (96.0 - i * 14.0) * s))
		var a0 := t * (2.0 + i) + i
		draw_arc(Vector2.ZERO, 1.0, a0, a0 + 3.4, 24, col, 5.0 / maxf(s * (52.0 - i * 8.0) / 52.0, 0.2))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
