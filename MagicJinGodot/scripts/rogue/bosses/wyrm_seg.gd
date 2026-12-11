class_name WyrmSeg
extends Enemy
# Una vertebra della Serpe d'Ossa: si puo' colpire, e una parte del danno arriva alla testa. Da sola non muore.

var head: Wyrm
var idx := 0
var heading := 0.0
var art: Node2D

func setup(game: Game, p_head: Wyrm, i: int, at: Vector2) -> void:
	kind = "wyrmseg"
	head = p_head
	idx = i
	var sz := 54.0 - float(i) * 1.7
	init_enemy(game, Vector2(at.x, at.y + sz * 0.5), sz, sz)
	hp = 999
	max_hp = 999
	bones = false
	z_index = Cfg.Z_ENEMY - 1
	fire_light.enabled = false
	art = Node2D.new()
	art.draw.connect(_draw_art)
	add_child(art)
	visible = false

# la testa la rimette al suo posto lungo la scia; "ahead" e' il pezzo che la precede
func place(c: Vector2, ahead: Vector2) -> void:
	if dead:
		return
	b.x = c.x
	b.y = c.y + b.h * 0.5
	var d := ahead - c
	if d.length() > 1.0:
		heading = d.angle()
	position = Vector2(b.x, b.y)
	untargetable = c.y > head.floor_y() - 4.0
	visible = c.y < head.floor_y() + 14.0

func tick(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt)
	if head == null or not is_instance_valid(head) or head.dead:
		dead = true
		return
	if visible and not untargetable and head.rise <= 0.0:
		var p := g.player
		if not p.dead and b.rect().grow(-9.0).intersects(p.rect()):
			p.hurt(1, b.x)
	if visible:
		Redraw.req(art)

func hurt(dmg: int, o: Dictionary = {}) -> String:
	if dead or head == null or head.dead or untargetable or head.rise > 0.0:
		return "ignored"
	if head.invuln:
		return "blocked"
	flash = 0.1
	if not o.has("dot"):
		if head.fwd_cd > 0.0:
			return "hit"
		head.fwd_cd = 0.2
	var o2 := o.duplicate()
	o2["kb"] = 0.0
	o2["stun"] = 0.0
	Fx.I.burst(mid(), 4, {"speed": [80.0, 300.0], "life": [0.2, 0.5], "size": [3.0, 7.0], "colors": [Color(0.93, 0.9, 0.8)], "add": false, "grav": 900.0, "coll": true})
	return head.hurt(maxi(1, roundi(float(dmg) * 0.6)), o2)

func die(_o: Dictionary = {}) -> void:
	dead = true

func _draw_art() -> void:
	WyrmArt.segment(art, self)
