class_name Bomber
extends Skeleton
# Scheletro artificiere: corre incontro alla strega con un barilotto di polvere, accende la miccia e salta in aria.
# Se muore di fiamma (o a miccia accesa) esplode lo stesso, e porta con se' chi gli sta vicino.

const FUSE := 0.9
const R := 150.0

var lit := false
var boom_done := false
var beep_t := 0.0

# a miccia accesa i colpi non lo fermano
func hurt(dmg: int, o: Dictionary = {}) -> String:
	var was := state
	var left := state_t
	var r := super.hurt(dmg, o)
	if was == "windup" and not dead and state != "windup":
		state = "windup"
		state_t = left
	return r

func think(dt: float) -> void:
	if state != "windup":
		super.think(dt)
		return
	if g.args.has("noai"):
		b.vx = 0.0
		return
	state_t -= dt
	face = 1 if g.player.b.x > b.x else -1
	b.vx = U.approach(b.vx, 0.0 if blocked(face) else face * 130.0, 900.0 * dt)
	beep_t -= dt
	if beep_t <= 0.0:                                   # il ticchettio si fa fitto
		beep_t = 0.07 + 0.2 * clampf(state_t / FUSE, 0.0, 1.0)
		Sfx.play("ping", 0.3, 1.7)
	if randf() < dt * 50.0:
		Fx.I.add_l.spawn(Vector2(b.x + face * 26.0, b.y - 108.0), Vector2(randf_range(-90.0, 90.0), randf_range(-220.0, -60.0)), randf_range(0.15, 0.35), randf_range(4.0, 8.0), 1.0, Color(2.0, 1.4, 0.6, 1.0), Color(1.0, 0.3, 0.05, 0.0), 0.0, 0.0, 0, false)
	if state_t <= 0.0:
		_self_destruct()

func _chase(dt: float, dx: float, dy: float, adx: float, see: bool) -> void:
	if not see:
		lost_t += dt
		if lost_t > 2.5:
			go("patrol", 2.0)
			return
	else:
		lost_t = 0.0
	face = 1 if dx > 0.0 else -1
	b.vx = 0.0
	if see and adx < 120.0 and absf(dy) < 110.0:
		lit = true
		go("windup", FUSE * Settings.pace_mul())
		Sfx.play("fuse", 0.8)
	elif not blocked(face):
		b.vx = face * chase_speed

func _self_destruct() -> void:
	if dead:
		return
	loot_mana = 0.0                 # chi si fa saltare da solo non lascia bottino
	loot_hp = 0.0
	hp = 0
	die({})

func die(o: Dictionary = {}) -> void:
	var boom := lit or o.has("burn") or burn_t > 0.0
	super.die(o)
	if boom and not boom_done:
		boom_done = true
		_blast()

func _blast() -> void:
	var c := mid()
	Sfx.play("boom", 1.0, 0.95)
	Fx.I.shake(17.0, 0.35)
	Fx.I.pulse(c, 480.0, 0.45, Color(1.0, 0.55, 0.2), 2.4, true)
	Fx.I.x.ring(c, R * 1.2, 0.3, Color(2.0, 1.0, 0.4, 1.0))
	Fx.I.x.tongue_burst(c + Vector2(0.0, 24.0), 7, R * 1.4, 46.0, 0.5, 0, 2.6)
	Fx.I.burst(c, 24, {"speed": [160.0, 680.0], "life": [0.25, 0.65], "size": [10.0, 28.0], "colors": [Color(1.0, 0.95, 0.7), Color(1.0, 0.65, 0.2), Color(1.0, 0.4, 0.1)], "drag": 3.0, "grav": -100.0})
	Fx.I.burst(c, 9, {"speed": [40.0, 200.0], "life": [0.8, 1.6], "size": [28.0, 60.0], "colors": [Color(0.12, 0.09, 0.14, 0.6)], "add": false, "grav": -110.0, "drag": 1.5, "end": 1.8})
	var p := g.player
	if not p.dead and (p.mid() - c).length() < R:
		p.hurt(2, c.x)
	for e in g.enemies:
		if e == self or e.dead or e.untargetable or e.rise > 0.0 or e.state == "dormant":
			continue
		var d: float = ((e.mid() as Vector2) - c).length()
		if d < R + float(e.b.w) * 0.5:
			e.hurt(6, {"from_x": c.x, "kb": 1.4, "burn": 2.0, "stun": 0.4, "pierce": true})
	for br in g.barrels:
		if not br.dead and not br.lit and (br.center() - c).length() < R:
			br.ignite(0.18)
	g.level.open_secrets_near(c, R * 1.3)
