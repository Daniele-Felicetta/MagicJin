class_name FlameVent
extends Node2D
# Getto di fiamma: una grata nel pavimento sputa una colonna di fuoco a intervalli (calma, avviso, fiamma).
# Brucia anche gli scheletri che ci camminano sopra.

const PERIOD := 4.2
const WARN := 0.9
const BURN := 1.1
const REACH := 230.0
const HALF := 38.0

var g: Game
var t := 0.0
var dead := false
var hit_t := 0.0
var lit_drawn := false           # l'ultimo disegno del bagliore era acceso: serve un altro disegno per spegnerlo
var glow: Node2D
var light: PointLight2D

func setup(game: Game, feet: Vector2, offset: float) -> void:
	g = game
	position = feet
	t = offset
	z_index = Cfg.Z_PROP + 1
	glow = Node2D.new()
	glow.material = U.add_mat()
	glow.z_index = 1
	glow.draw.connect(_draw_glow)
	add_child(glow)
	light = PointLight2D.new()
	light.texture = U.light_tex()
	light.color = Color(1.0, 0.5, 0.15)
	light.height = 120.0
	light.energy = 0.0
	light.texture_scale = 3.2
	light.position = Vector2(0.0, -110.0)
	add_child(light)

# 0 calma, 1 avviso, 2 fiamma
func state() -> int:
	var c := fposmod(t, PERIOD)
	if c < PERIOD - WARN - BURN:
		return 0
	if c < PERIOD - BURN:
		return 1
	return 2

func heat() -> float:
	var s := state()
	if s == 2:
		return 1.0
	if s == 1:
		return clampf((fposmod(t, PERIOD) - (PERIOD - WARN - BURN)) / WARN, 0.0, 1.0)
	return 0.0

func tick(dt: float) -> void:
	var old := state()
	t += dt
	var s := state()
	var p := g.player
	var near := absf(p.b.x - position.x) < 1200.0 and absf(p.b.y - position.y) < 900.0
	if s != old and near:
		Sfx.play("fuse" if s == 1 else "vent", 0.5 if s == 1 else 0.7)
	var on := s != 0
	if light.enabled != on:
		light.enabled = on            # spenta quando e' calma: il motore non la considera nemmeno
	if on:
		light.energy = 0.5 + 0.3 * sin(t * 30.0) if s == 1 else 2.0 + 0.4 * sin(t * 41.0)
	if s == 1 and randf() < dt * 30.0:
		Fx.I.add_l.spawn(position + Vector2(randf_range(-HALF, HALF), -6.0), Vector2(randf_range(-30, 30), randf_range(-140, -60)), randf_range(0.2, 0.5), randf_range(4.0, 8.0), 1.5, Color(1.8, 0.8, 0.3, 0.9), Color(1.0, 0.3, 0.05, 0.0), 0.0, 0.0, 0, false)
	if s == 2:
		hit_t -= dt
		var r := Rect2(position.x - HALF, position.y - REACH, HALF * 2.0, REACH)
		if not p.dead and r.intersects(p.rect()):
			p.hurt(1, position.x)
		if hit_t <= 0.0:
			hit_t = 0.4
			for e in g.enemies:
				if not e.dead and e.state != "dormant" and r.intersects(e.rect()):
					e.hurt(1, {"from_x": position.x, "kb": 0.2, "burn": 2.0, "stun": 0.1})
	# la grata e' ferma (si disegna una volta sola); il bagliore si ridisegna solo mentre c'e' fuoco, e un'ultima volta per spegnerlo
	if near and (on or lit_drawn):
		Redraw.req(glow)

func _draw() -> void:
	BoneArt.quad(self, Vector2(-HALF - 6.0, 3.0), Vector2(HALF + 6.0, 3.0), Vector2(HALF, -8.0), Vector2(-HALF, -8.0), Color(0.13, 0.11, 0.15))
	for i in 6:
		var x := -HALF + 7.0 + float(i) * 12.5
		draw_line(Vector2(x, -2.0), Vector2(x, -7.0), Color(0.03, 0.02, 0.03), 3.0)
	draw_line(Vector2(-HALF - 6.0, -8.0), Vector2(HALF + 6.0, -8.0), Color(0.36, 0.33, 0.4), 1.6)

func _draw_glow() -> void:
	var h := heat()
	lit_drawn = h > 0.0
	if h <= 0.0:
		return
	var s := state()
	glow.draw_rect(Rect2(-HALF + 3.0, -7.0, HALF * 2.0 - 6.0, 4.0), Color(1.6, 0.55, 0.15, 0.85 * h))
	if s == 1:
		FlameArt.draw(glow, Vector2(0.0, -4.0), 30.0 + 50.0 * h, 30.0, t, 0.0, 0, 0.0)
		return
	var k := clampf((fposmod(t, PERIOD) - (PERIOD - BURN)) / 0.15, 0.0, 1.0)
	var fh := REACH * (0.55 + 0.45 * k)
	FlameArt.draw(glow, Vector2(-15.0, -4.0), fh, 46.0, t, 0.0, 0, 0.0)
	FlameArt.draw(glow, Vector2(15.0, -4.0), fh * 0.9, 46.0, t, 1.7, 0, 0.0)
	FlameArt.draw(glow, Vector2(0.0, -4.0), fh * 1.05, 40.0, t, 3.1, 0, 0.0)
	glow.draw_texture_rect(U.glow_tex(), Rect2(-90.0, -fh - 40.0, 180.0, fh + 90.0), false, Color(1.0, 0.45, 0.1, 0.3))
