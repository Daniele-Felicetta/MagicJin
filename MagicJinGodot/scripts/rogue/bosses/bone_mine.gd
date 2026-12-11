class_name BoneMine
extends Node2D
# Una vertebra staccata dalla Serpe: cade, ticchetta e scoppia in una corona di schegge. Sta fra le trappole.

var g: Game
var t := 0.0
var fuse := 1.4
var vy := -180.0
var landed := false
var dead := false

static func spawn(game: Game, pos: Vector2, p_fuse: float) -> BoneMine:
	var m := BoneMine.new()
	m.g = game
	m.position = pos
	m.fuse = p_fuse
	m.z_index = Cfg.Z_PROJ
	game.world.add_child(m)
	game.traps.append(m)
	return m

func tick(dt: float) -> void:
	if dead:
		return
	t += dt
	if not landed:
		vy += 1500.0 * dt
		var ny := position.y + vy * dt
		if vy > 0.0 and g.level.solid_px(position.x, ny + 18.0):
			landed = true
		else:
			position.y = ny
		if position.y > g.level.world_h:
			dead = true
	if t >= fuse:
		_burst()
	Redraw.req(self)

func _burst() -> void:
	dead = true
	Sfx.play("boom", 0.55, 1.35)
	Fx.I.shake(8.0, 0.2)
	Fx.I.pulse(position, 260.0, 0.35, Color(1.0, 0.65, 0.3), 1.4, true)
	Fx.I.burst(position, 14, {"speed": [100.0, 420.0], "life": [0.3, 0.8], "size": [5.0, 13.0], "colors": [Color(0.9, 0.86, 0.72), Color(1.0, 0.7, 0.3)], "grav": 800.0, "coll": true})
	for i in 7:
		var a := -PI + PI * float(i) / 6.0
		BossProj.shoot(g, "shard", position + Vector2(cos(a) * 18.0, -12.0), Vector2.from_angle(a) * 430.0)
	if not g.player.dead and g.player.mid().distance_to(position) < 92.0:
		g.player.hurt(1, position.x)

func _draw() -> void:
	var k := clampf(t / fuse, 0.0, 1.0)
	var blink := 0.5 + 0.5 * sin(t * (10.0 + 38.0 * k * k))
	draw_set_transform(Vector2.ZERO, 0.0 if landed else t * 7.0, Vector2.ONE)
	for side: float in [-1.0, 1.0]:
		draw_polyline(PackedVector2Array([Vector2(side * 8.0, 0.0), Vector2(side * 22.0, -6.0), Vector2(side * 26.0, -18.0)]), BoneArt.BONE_SH, 5.0)
	draw_circle(Vector2.ZERO, 16.0, BoneArt.BONE_SH)
	draw_circle(Vector2(0.0, -1.0), 13.0, BoneArt.BONE.lerp(Color(1.0, 0.4, 0.2), blink * k))
	draw_circle(Vector2.ZERO, 5.0, Color(1.0, 0.35 + 0.5 * blink, 0.15))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_texture_rect(U.glow_tex(), Rect2(-40.0, -40.0, 80.0, 80.0), false, Color(1.0, 0.45, 0.15, 0.25 + 0.5 * blink * k))
