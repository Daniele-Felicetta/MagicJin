class_name Familiar
extends Node2D
# Corvo spettrale (dono "Corvo spettrale"): ruota attorno alla strega e si lancia sui nemici vicini.

var g: Game
var vel := Vector2.ZERO
var t := 0.0
var flap := 0.0
var face := 1.0
var state := "orbit"           # orbit (ruota), dive (si lancia), back (torna)
var cd := 1.0
var target = null
var glow: Node2D
var last_x := 0.0

static func summon(game: Game) -> void:
	if game.familiar != null:
		return
	var f := Familiar.new()
	game.world.add_child(f)
	f.setup(game)
	game.familiar = f

func setup(game: Game) -> void:
	g = game
	z_index = Cfg.Z_PLAYER + 1
	position = g.player.mid() + Vector2(0.0, -90.0)
	last_x = position.x
	glow = Node2D.new()
	glow.material = U.add_mat()
	glow.draw.connect(_draw_glow)
	add_child(glow)

func _find():
	var best = null
	var bd := 580.0
	for e in g.enemies:
		if e.dead or e.untargetable or e.state == "dormant" or e.rise > 0.0:
			continue
		var d: float = (e.mid() - position).length()
		if d < bd and not g.level.ray(position.x, position.y, e.mid().x, e.mid().y):
			bd = d
			best = e
	return best

func tick(dt: float) -> void:
	t += dt
	cd -= dt
	var p := g.player
	var home := p.mid() + Vector2(cos(t * 1.7) * 90.0 - float(p.face) * 30.0, -96.0 + sin(t * 2.6) * 26.0)
	if position.distance_to(p.mid()) > 1000.0:
		position = home
		reset_physics_interpolation()
	match state:
		"orbit":
			position = position.lerp(home, 1.0 - exp(-5.0 * dt))
			flap += dt * 11.0
			if cd <= 0.0 and not p.dead:
				target = _find()
				if target != null:
					state = "dive"
					vel = Vector2.ZERO
		"dive":
			if target == null or target.dead:
				state = "back"
				cd = 0.5
			else:
				var to: Vector2 = target.mid() - position
				if to.length() < 46.0:
					target.hurt(2, {"from_x": position.x, "kb": 0.6, "stun": 0.25, "spirit": true})
					Sfx.play("caw", 0.35, 1.3)
					Fx.I.burst(position, 8, {"speed": [80.0, 320.0], "life": [0.2, 0.5], "size": [5.0, 11.0], "colors": [Color(0.75, 0.55, 1.0), Color.WHITE]})
					state = "back"
					cd = 1.3
				else:
					vel = vel.lerp(to.normalized() * 980.0, 1.0 - exp(-10.0 * dt))
					position += vel * dt
					flap += dt * 24.0
		"back":
			position = position.lerp(home, 1.0 - exp(-4.0 * dt))
			flap += dt * 16.0
			if position.distance_to(home) < 70.0:
				state = "orbit"
	var dx := position.x - last_x
	if absf(dx) > 0.4:
		face = 1.0 if dx > 0.0 else -1.0
	last_x = position.x
	if randf() < dt * 22.0:
		Fx.I.add_l.spawn(position + Vector2(randf_range(-10, 10), randf_range(-14, 4)), Vector2(randf_range(-20, 20), randf_range(10, 50)), randf_range(0.3, 0.6), randf_range(4.0, 8.0), 1.5, Color(1.0, 0.7, 2.0, 0.7), Color(0.5, 0.3, 1.0, 0.0), 0.0, 0.0, 0, false)
	Redraw.req(self)
	Redraw.req(glow)

func _draw() -> void:
	FaunaArt.crow(self, {"x": 0.0, "y": 0.0, "face": face, "st": "fly", "t": t, "ph": flap})

func _draw_glow() -> void:
	var tex := U.glow_tex()
	glow.draw_texture_rect(tex, Rect2(-46.0, -52.0, 92.0, 92.0), false, Color(0.5, 0.3, 1.0, 0.32))
	glow.draw_texture_rect(tex, Rect2(face * 13.0 - 7.0, -22.0, 14.0, 14.0), false, Color(1.6, 1.2, 2.6, 0.95))
