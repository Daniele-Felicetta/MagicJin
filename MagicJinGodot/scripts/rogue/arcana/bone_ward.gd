class_name BoneWard
extends Node2D
# Arcano: sei ossa ruotano attorno alla strega, fermano i proiettili e feriscono chi si avvicina.

const COUNT := 6

var g: Game
var t := 0.0
var dead := false
var dur := 8.0
var hit_t := {}             # nemico -> tempo prima di poterlo colpire ancora

static func cast(game: Game, w: Witch) -> void:
	for n in game.traps:
		if n is BoneWard:
			n.dead = true
	var b := BoneWard.new()
	b.g = game
	b.dur = 7.0 + float(Arcana.level(game))
	b.position = w.mid()
	b.z_index = Cfg.Z_PLAYER + 1
	game.world.add_child(b)
	game.traps.append(b)
	Sfx.play("rattle", 1.0, 0.8)
	Sfx.play("summon", 0.6, 1.4)

func bone_pos(i: int) -> Vector2:
	var a := t * 4.2 + float(i) * TAU / float(COUNT)
	var r := 92.0 * minf(1.0, t * 3.0)
	return Vector2(cos(a) * r, sin(a) * r * 0.78)

func tick(dt: float) -> void:
	t += dt
	var p := g.player
	position = p.mid()
	if t > dur or p.dead:
		dead = true
		return
	for k in hit_t.keys():
		hit_t[k] = float(hit_t[k]) - dt
		if hit_t[k] <= 0.0:
			hit_t.erase(k)
	for i in COUNT:
		var bp := position + bone_pos(i)
		for q in g.projs:
			if not q.owner_p and not q.dead and q.kind != "wave" and q.position.distance_to(bp) < q.r + 16.0:
				q.shot()
		for e in g.enemies:
			if e.dead or e.untargetable or e.state == "dormant" or hit_t.has(e):
				continue
			if U.rect_circle(e.rect(), bp, 16.0):
				hit_t[e] = 0.55
				e.hurt(Arcana.dmg(g, 2.0), {"from_x": position.x, "kb": 0.7, "stun": 0.2, "spirit": true})
				Fx.I.burst(bp, 7, {"speed": [100.0, 360.0], "life": [0.15, 0.35], "size": [4.0, 9.0], "colors": [Color(1.0, 0.95, 0.8)]})
	Redraw.req_always(self)

func _draw() -> void:
	var fade := clampf((dur - t) / 1.0, 0.0, 1.0)
	if fade < 1.0 and int(t * 16.0) % 2 == 0:
		fade *= 0.45
	var tex := U.glow_tex()
	for i in COUNT:
		var p := bone_pos(i)
		var a := t * 9.0 + float(i)
		var d := Vector2.from_angle(a) * 15.0
		draw_texture_rect(tex, Rect2(p.x - 22.0, p.y - 22.0, 44.0, 44.0), false, Color(0.9, 0.85, 0.6, 0.3 * fade))
		var bone := Color(0.95, 0.91, 0.78, fade)
		draw_line(p - d, p + d, bone, 6.0)
		for end in [p - d, p + d]:
			var n := d.orthogonal().normalized() * 3.6
			draw_circle(end + n, 4.0, bone)
			draw_circle(end - n, 4.0, bone)
