class_name PendulumTrap
extends Node2D
# Lama oscillante appesa al soffitto: si passa sotto quando e' sui lati, o con il Passo d'ombra.

const AMP := 0.95
const PERIOD := 2.7
const R := 54.0

var g: Game
var len := 500.0
var t := 0.0
var dead := false

func setup(game: Game, pivot: Vector2, length: float, offset: float) -> void:
	g = game
	position = pivot
	len = length
	t = offset
	z_index = Cfg.Z_ENEMY

func angle() -> float:
	return AMP * sin(TAU * t / PERIOD)

func blade() -> Vector2:
	var a := angle()
	return position + Vector2(sin(a), cos(a)) * len

func tick(dt: float) -> void:
	var prev := angle()
	t += dt
	var a := angle()
	var p := g.player
	if prev * a <= 0.0 and absf(p.b.x - position.x) < 1000.0:
		Sfx.play("pendulum", 0.45)
	var bp := blade()
	if not p.dead and U.rect_circle(p.rect(), bp, R - 6.0):
		p.hurt(1, bp.x)
	if absf(p.b.x - position.x) < 1300.0:
		Redraw.req(self)

func _draw() -> void:
	var a := angle()
	var bp := Vector2(sin(a), cos(a)) * len
	var steel := Color(0.55, 0.56, 0.64)
	draw_circle(Vector2.ZERO, 15.0, Color(0.16, 0.14, 0.18))
	draw_circle(Vector2.ZERO, 7.0, Color(0.4, 0.38, 0.46))
	draw_line(Vector2.ZERO, bp, Color(0.2, 0.18, 0.24), 5.0)
	var n := int(len / 28.0)
	for i in range(1, n):
		draw_circle(bp * (float(i) / float(n)), 5.5, Color(0.34, 0.32, 0.4))
	# disco dentato che ruota mentre oscilla
	var rot := -a * 2.2 + t * 1.5
	for i in 10:
		var d := Vector2.from_angle(rot + float(i) * TAU / 10.0)
		var o := d.orthogonal()
		BoneArt.tri(self, bp + d * R * 0.75 + o * 11.0, bp + d * R * 1.04, bp + d * R * 0.75 - o * 11.0, steel)
	draw_circle(bp, R * 0.8, Color(0.42, 0.43, 0.5))
	draw_circle(bp, R * 0.8 - 5.0, Color(0.3, 0.31, 0.38))
	draw_arc(bp, R * 0.55, rot, rot + 1.6, 12, Color(0.8, 0.82, 0.92, 0.7), 3.0)
	draw_circle(bp, 12.0, Color(0.1, 0.09, 0.12))
	draw_circle(bp, 5.0, Color(0.55, 0.52, 0.6))
