class_name FallingSpike
extends Node2D
# Punta di pietra appesa al soffitto: quando la strega le passa sotto trema e poi precipita.

const LEN := 78.0
const HALFW := 17.0

var g: Game
var state := "hang"            # hang (appesa), shake (trema), fall (cade)
var st := 0.0
var vy := 0.0
var hit := false
var dead := false

func setup(game: Game, top: Vector2) -> void:
	g = game
	position = top
	z_index = Cfg.Z_ENEMY

func tick(dt: float) -> void:
	var p := g.player
	match state:
		"hang":
			if not p.dead and absf(p.b.x - position.x) < 80.0 and p.b.y > position.y + 120.0 and p.b.y < position.y + 1100.0:
				state = "shake"
				st = 0.7
				Sfx.play("scrape", 0.6, 0.7)
		"shake":
			st -= dt
			if randf() < dt * 30.0:
				Fx.I.burst(position + Vector2(randf_range(-12.0, 12.0), 4.0), 1, {"ang": PI / 2.0, "spread": 0.6, "speed": [20.0, 90.0], "life": [0.4, 0.8], "size": [4.0, 9.0], "colors": [Color(0.42, 0.4, 0.48, 0.7)], "add": false, "grav": 500.0})
			if st <= 0.0:
				state = "fall"
				vy = 0.0
		"fall":
			vy = minf(vy + 3200.0 * dt, 1700.0)
			position.y += vy * dt
			var r := Rect2(position.x - HALFW, position.y, HALFW * 2.0, LEN)
			if not hit and not p.dead and r.intersects(p.rect()) and p.hurt(1, position.x):
				hit = true
			if g.level.solid_px(position.x, position.y + LEN):
				_impact()
				return
	if absf(p.b.x - position.x) < 1300.0:
		Redraw.req(self)

func _impact() -> void:
	dead = true
	var tip := position + Vector2(0.0, LEN)
	var near := clampf(1.0 - absf(g.player.b.x - tip.x) / 1100.0, 0.0, 1.0)
	Sfx.play("rockfall", 0.3 + 0.7 * near)
	Fx.I.shake(9.0 * near, 0.2)
	Fx.I.burst(tip, 16, {"ang": -PI / 2.0, "spread": 2.2, "speed": [80.0, 420.0], "life": [0.4, 0.9], "size": [5.0, 13.0], "colors": [Color(0.46, 0.43, 0.52), Color(0.3, 0.28, 0.36)], "add": false, "grav": 1400.0, "coll": true})
	var r := Rect2(tip.x - 60.0, tip.y - 90.0, 120.0, 100.0)
	for e in g.enemies:
		if not e.dead and e.state != "dormant" and r.intersects(e.rect()):
			e.hurt(3, {"from_x": tip.x, "kb": 0.6, "stun": 0.4})

func _draw() -> void:
	var o := Vector2(randf_range(-2.0, 2.0), 0.0) if state == "shake" else Vector2.ZERO
	var stone := Color(0.36, 0.34, 0.42)
	BoneArt.tri(self, o + Vector2(-HALFW, 0.0), o + Vector2(0.0, 0.0), o + Vector2(0.0, LEN), Color(0.46, 0.44, 0.54))
	BoneArt.tri(self, o + Vector2(0.0, 0.0), o + Vector2(HALFW, 0.0), o + Vector2(0.0, LEN), Color(0.26, 0.24, 0.32))
	draw_line(o + Vector2(-HALFW, 0.0), o + Vector2(0.0, LEN), Color(0.7, 0.68, 0.78, 0.6), 1.4)
	draw_rect(Rect2(o.x - HALFW - 5.0, -6.0, HALFW * 2.0 + 10.0, 8.0), stone)
