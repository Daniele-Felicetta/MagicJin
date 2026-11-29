class_name Remains
extends Node2D
# Resti di uno scheletro abbattuto: un cerchio di rune verdi sul punto in cui e' caduto.
# Finche' dura, la strega puo' risvegliarli come servo d'ombra (tasto E).

const LIFE := 16.0

var g: Game
var age := 0.0
var life := LIFE
var dead := false
var near := false              # la strega e' abbastanza vicina per risvegliarli
var seed_v := randf() * 10.0

func setup(game: Game, feet: Vector2) -> void:
	g = game
	position = feet
	z_index = Cfg.Z_PROP + 1
	material = U.add_mat()

func tick(dt: float) -> void:
	age += dt
	life -= dt
	if life <= 0.0:
		dead = true
		return
	var p := g.player
	near = not p.dead and p.mid().distance_to(position) < Minions.RANGE
	if randf() < dt * (7.0 if near else 2.5):
		Fx.I.add_l.spawn(position + Vector2(randf_range(-34, 34), -4.0), Vector2(randf_range(-14, 14), randf_range(-110, -50)), randf_range(0.7, 1.3), randf_range(5.0, 10.0), 2.0, Color(0.5, 1.5, 1.1, 0.8), Color(0.2, 0.9, 0.7, 0.0), 0.0, 0.0, 0, false)
	Redraw.req_lazy(self)

func _draw() -> void:
	var k := clampf(life / 2.0, 0.0, 1.0) * clampf(age / 0.25, 0.0, 1.0)
	var pulse := 0.65 + 0.35 * sin(age * 3.2 + seed_v)
	var a := (0.95 if near else 0.4) * k * pulse
	draw_set_transform(Vector2(0, -3), 0.0, Vector2(1.0, 0.2))
	draw_arc(Vector2.ZERO, 66.0, 0.0, TAU, 28, Color(0.3, 1.3, 0.95, 0.6 * a), 4.0)
	draw_arc(Vector2.ZERO, 40.0, 0.0, TAU, 22, Color(0.5, 1.6, 1.1, 0.5 * a), 3.0)
	for i in 6:
		var an := TAU * float(i) / 6.0 + age * (0.8 if near else 0.25)
		draw_line(Vector2.from_angle(an) * 40.0, Vector2.from_angle(an) * 66.0, Color(0.5, 1.6, 1.1, 0.45 * a), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var tex := U.glow_tex()
	draw_texture_rect(tex, Rect2(-52, -78, 104, 104), false, Color(0.2, 1.0, 0.75, 0.3 * a))
	if near:
		draw_texture_rect(tex, Rect2(-22, -64, 44, 70), false, Color(0.4, 1.4, 1.0, 0.35 * k * pulse))
