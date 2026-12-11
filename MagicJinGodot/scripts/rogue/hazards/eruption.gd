class_name Eruption
extends Node2D
# Punte d'ossa che erompono dal pavimento: la crepa avvisa, poi la colonna scatta e si ritira. Sta fra le trappole.

const WARN := 0.75
const UP := 0.1
const HOLD := 0.3
const DOWN := 0.3

var g: Game
var t := 0.0
var delay := 0.0
var dead := false
var dmg := 1
var tall := 150.0
var half := 30.0
var struck := false
var popped := false

static func spawn(game: Game, feet: Vector2, p_delay: float = 0.0, p_tall: float = 150.0) -> Eruption:
	var e := Eruption.new()
	e.g = game
	e.position = feet
	e.delay = p_delay
	e.tall = p_tall
	e.z_index = Cfg.Z_PROP + 2
	game.world.add_child(e)
	game.traps.append(e)
	return e

func tick(dt: float) -> void:
	if dead:
		return
	t += dt
	var u := t - delay
	if u < 0.0:
		return
	if u >= WARN and not popped:
		popped = true
		Sfx.play("slam", 0.35)
		Fx.I.burst(position, 9, {"ang": -PI / 2.0, "spread": 1.8, "speed": [140.0, 460.0], "life": [0.3, 0.7], "size": [6.0, 16.0], "colors": [Color(0.6, 0.55, 0.45), Color(0.4, 0.35, 0.5)], "add": false, "grav": 1100.0, "coll": true})
	if u >= WARN and u < WARN + UP + HOLD and not struck:
		var k := clampf((u - WARN) / UP, 0.0, 1.0)
		var r := Rect2(position.x - half, position.y - tall * k, half * 2.0, tall * k)
		if not g.player.dead and r.intersects(g.player.rect()):
			struck = g.player.hurt(dmg, position.x)
	if u < WARN and randf() < dt * 22.0:
		Fx.I.add_l.spawn(position + Vector2(randf_range(-half, half), -4.0), Vector2(randf_range(-20, 20), randf_range(-90, -30)), 0.4, 5.0, 1.0, Color(1.8, 0.4, 0.35, 0.9), Color(0.8, 0.1, 0.1, 0.0), 0.0, 0.0, 0, false)
	if u > WARN + UP + HOLD + DOWN:
		dead = true
	Redraw.req(self)

func _draw() -> void:
	var u := t - delay
	if u < 0.0:
		return
	if u < WARN:
		var k := u / WARN
		draw_texture_rect(U.glow_tex(), Rect2(-half * 1.8, -22.0, half * 3.6, 32.0), false, Color(1.6, 0.25, 0.2, 0.35 + 0.55 * k))
		for i in 5:
			var x := -half + float(i) * half * 0.5
			draw_line(Vector2(x, -1.0), Vector2(x + 9.0 * sin(float(i) * 2.3), -6.0 - 10.0 * k), Color(2.0, 0.6, 0.4, 0.9), 2.0)
		return
	var rise := clampf((u - WARN) / UP, 0.0, 1.0)
	if u > WARN + UP + HOLD:
		rise = clampf(1.0 - (u - WARN - UP - HOLD) / DOWN, 0.0, 1.0)
	var bone := Color(0.86, 0.82, 0.7)
	var shade := Color(0.5, 0.45, 0.4)
	for i in 4:
		var x := -half + 4.0 + float(i) * (half * 2.0 - 8.0) / 3.0
		var h := tall * rise * (1.0 if i % 2 == 1 else 0.72)
		var lean := (float(i) - 1.5) * 7.0
		BoneArt.tri(self, Vector2(x - 11.0, 0.0), Vector2(x + 11.0, 0.0), Vector2(x + lean, -h), shade)
		BoneArt.tri(self, Vector2(x - 6.0, 0.0), Vector2(x + 3.0, 0.0), Vector2(x + lean, -h), bone)
	draw_texture_rect(U.glow_tex(), Rect2(-half * 2.0, -40.0, half * 4.0, 56.0), false, Color(0.9, 0.3, 0.6, 0.35 * rise))
