class_name Beam
extends Node2D
# Raggio spettrale di un boss: una linea sottile avvisa, poi il raggio si accende e spazza.

var g: Game
var ang := 0.0
var sweep := 0.0             # radianti al secondo mentre e' acceso
var warn := 0.9
var dur := 0.7
var wide := 36.0
var reach := 1600.0
var t := 0.0
var dead := false
var length := 0.0
var follow: Node2D           # il boss da cui parte (se si muove, il raggio lo segue)
var offset := Vector2.ZERO

static func spawn(game: Game, from: Node2D, p_offset: Vector2, p_ang: float, p_sweep: float, p_warn: float = 0.9, p_dur: float = 0.7) -> Beam:
	var b := Beam.new()
	b.g = game
	b.follow = from
	b.offset = p_offset
	b.position = from.position + p_offset
	b.ang = p_ang
	b.sweep = p_sweep
	b.warn = p_warn
	b.dur = p_dur
	b.z_index = Cfg.Z_PROJ
	b.material = U.add_mat()
	game.world.add_child(b)
	game.traps.append(b)
	return b

func _measure() -> float:
	var d := Vector2.from_angle(ang)
	var l := 0.0
	while l < reach:
		l += 24.0
		var q := position + d * l
		if g.level.solid_px(q.x, q.y):
			break
	return l

func tick(dt: float) -> void:
	if dead:
		return
	t += dt
	if follow != null and is_instance_valid(follow):
		position = follow.position + offset
		if "dead" in follow and follow.dead:
			dead = true
			return
	if t >= warn:
		if t - dt < warn:
			Sfx.play("boom", 0.5)
			Fx.I.shake(9.0, 0.3)
		ang += sweep * dt
	length = _measure()
	if t >= warn and t < warn + dur:
		var p := g.player
		var m := p.mid()
		var d := Vector2.from_angle(ang)
		var along := clampf((m - position).dot(d), 0.0, length)
		if not p.dead and (position + d * along).distance_to(m) < wide * 0.5 + 22.0:
			p.hurt(1, position.x)
	if t > warn + dur + 0.15:
		dead = true
	Redraw.req_always(self)

func _draw() -> void:
	var e := Vector2.from_angle(ang) * length
	if t < warn:
		var k := t / warn
		draw_line(Vector2.ZERO, e, Color(1.4, 0.7, 2.2, 0.25 + 0.5 * k), 2.0 + 2.0 * k)
		draw_texture_rect(U.glow_tex(), Rect2(-40.0 * k, -40.0 * k, 80.0 * k, 80.0 * k), false, Color(1.2, 0.8, 2.0, 0.9))
		return
	var f := clampf(1.0 - (t - warn - dur) / 0.15, 0.0, 1.0)
	var w := wide * (0.85 + 0.15 * sin(t * 60.0)) * f
	draw_line(Vector2.ZERO, e, Color(0.5, 0.2, 1.1, 0.35), w * 2.2)
	draw_line(Vector2.ZERO, e, Color(1.0, 0.6, 2.2, 0.8), w)
	draw_line(Vector2.ZERO, e, Color(2.6, 2.4, 3.0, 1.0), w * 0.35)
	draw_texture_rect(U.glow_tex(), Rect2(e.x - 60.0, e.y - 60.0, 120.0, 120.0), false, Color(1.2, 0.7, 2.2, 0.9 * f))
	draw_texture_rect(U.glow_tex(), Rect2(-60.0, -60.0, 120.0, 120.0), false, Color(1.2, 0.8, 2.4, 0.9 * f))
