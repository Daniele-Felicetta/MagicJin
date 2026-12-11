class_name FirePool
extends Node2D
# Pozza di fuoco sul pavimento. Ostile (boss, nemici ardenti) brucia la strega; amica (reliquie e poteri) brucia i nemici.

var g: Game
var t := 0.0
var life := 4.0
var half := 56.0
var friendly := false
var color_k := 0            # tipo di fiamma di FlameArt (0 fuoco, 1 spettrale, 2 viola)
var dead := false
var tick_t := 0.1
var light: PointLight2D

static func spawn(game: Game, feet: Vector2, p_life: float, p_half: float, p_friendly: bool, p_kind: int = 0) -> FirePool:
	var f := FirePool.new()
	f.g = game
	f.position = feet
	f.life = p_life
	f.half = p_half
	f.friendly = p_friendly
	f.color_k = p_kind
	f.z_index = Cfg.Z_PROP + 2
	f.material = U.add_mat()
	var l := PointLight2D.new()
	l.texture = U.light_tex()
	l.color = Color(1.0, 0.5, 0.15) if p_kind == 0 else (Color(0.3, 1.0, 0.6) if p_kind == 1 else Color(0.7, 0.35, 1.0))
	l.energy = 1.0
	l.texture_scale = p_half / 28.0
	l.height = 110.0
	l.position = Vector2(0.0, -40.0)
	f.add_child(l)
	f.light = l
	game.world.add_child(f)
	game.traps.append(f)
	return f

func strength() -> float:
	return minf(1.0, minf(t * 4.0, (life - t) * 2.0))

func tick(dt: float) -> void:
	if dead:
		return
	t += dt
	if t >= life:
		dead = true
		return
	var s := strength()
	light.energy = (0.8 + 0.2 * sin(t * 19.0)) * s
	var r := Rect2(position.x - half, position.y - 56.0, half * 2.0, 58.0)
	tick_t -= dt
	if friendly:
		if tick_t <= 0.0:
			tick_t = 0.45
			for e in g.enemies:
				if not e.dead and e.state != "dormant" and r.intersects(e.rect()):
					e.hurt(1, {"from_x": position.x, "kb": 0.0, "burn": 1.2, "stun": 0.0})
	elif s > 0.5 and not g.player.dead and r.intersects(g.player.rect()):
		g.player.hurt(1, position.x)
	if randf() < dt * half * 0.12:
		Fx.I.add_l.spawn(position + Vector2(randf_range(-half, half), -8.0), Vector2(randf_range(-20, 20), randf_range(-160, -60)), randf_range(0.3, 0.7), randf_range(3.0, 7.0), 1.0, Color(1.8, 0.9, 0.3, 0.9) if color_k == 0 else Color(0.5, 1.8, 1.0, 0.9), Color(1.0, 0.2, 0.05, 0.0), 0.0, 0.0, 0, false)
	Redraw.req(self)

func _draw() -> void:
	var s := strength()
	if s <= 0.0:
		return
	var n := maxi(2, int(half / 20.0))
	for i in n:
		var x := -half + (float(i) + 0.5) * half * 2.0 / float(n)
		var h := (34.0 + 22.0 * sin(t * 7.0 + float(i) * 1.9)) * s
		FlameArt.draw(self, Vector2(x, -2.0), h, 30.0, t, float(i) * 1.7, color_k, 0.0)
	var tint := Color(1.0, 0.42, 0.1, 0.35 * s) if color_k == 0 else Color(0.2, 1.0, 0.55, 0.3 * s)
	draw_texture_rect(U.glow_tex(), Rect2(-half * 1.4, -30.0, half * 2.8, 46.0), false, tint)
