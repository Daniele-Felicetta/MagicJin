class_name Powers
extends RefCounted
# Poteri di movimento che si trovano sconfiggendo i boss: cambiano come ci si muove nella discesa.

const ORDER := ["triplo", "planata", "schianto", "scia"]
const NAME := {"triplo": "Terzo respiro", "planata": "Ali di cenere", "schianto": "Schianto abissale", "scia": "Scia ardente"}
const DESC := {
	"triplo": "Un terzo salto\nin aria.",
	"planata": "Tieni premuto il salto\nper planare lentamente.",
	"schianto": "In aria, GIÙ + scatto:\nprecipiti invulnerabile, colpisci\ne sfondi i pavimenti incrinati.",
	"scia": "Il Passo d'ombra lascia\nfiamme che bruciano\nchi attraversi.",
}
const COLOR := {"triplo": Color(0.7, 0.85, 1.0), "planata": Color(0.75, 0.65, 1.0), "schianto": Color(0.65, 0.45, 1.0), "scia": Color(1.0, 0.55, 0.2)}

static func missing(g: Game) -> Array:
	var out: Array = []
	for id in ORDER:
		if not g.run.has_power(id):
			out.append(id)
	return out

static func learn(g: Game, id: String) -> void:
	if g.run.has_power(id):
		return
	g.run.powers.append(id)
	var p := g.player
	var col: Color = COLOR[id]
	Sfx.play("boon")
	Fx.I.pulse(p.mid(), 700.0, 1.1, col, 2.0, true)
	Fx.I.burst(p.mid(), 44, {"speed": [100.0, 620.0], "life": [0.6, 1.4], "size": [6.0, 16.0], "colors": [col, Color.WHITE], "grav": -160.0, "drag": 1.3})
	Fx.I.flash(col, 0.4)
	g.banner(NAME[id], 3.4, DESC[id].replace("\n", " "))

static func has(g: Game, id: String) -> bool:
	return g.run != null and g.run.has_power(id)

# planata: dal potere o dal mantello di nebbia
static func can_glide(g: Game) -> bool:
	return g.run != null and (g.run.has_power("planata") or g.run.has("mantello"))

static func extra_jumps(g: Game) -> int:
	return 2 if has(g, "triplo") else 1

# ---------- Schianto abissale ----------
static func start_slam(w: Witch) -> void:
	w.slamming = true
	w.dash_t = 0.0
	w.dash_inv = 1.4
	w.b.vx = 0.0
	w.b.vy = 600.0
	w.jumping = false
	Sfx.play("dash", 1.0, 0.7)
	Fx.I.pulse(w.mid(), 220.0, 0.3, Color(0.65, 0.4, 1.0), 1.4, true)

static func tick_slam(w: Witch, dt: float) -> void:
	var b := w.b
	var g := w.g
	b.vx = 0.0
	b.vy = minf(b.vy + 9000.0 * dt, 1900.0)
	w.dash_inv = maxf(w.dash_inv, 0.15)
	w.trail_t -= dt
	if w.trail_t <= 0.0:
		w.trail_t = 0.02
		w.view.trail_push(w.position, w.face)
	g.level.open_secrets_near(Vector2(b.x, b.y + 30.0), 70.0, true)       # sfonda il pavimento incrinato
	g.level.move_body(b, dt)
	if b.on_ground:
		if g.level.open_secrets_near(Vector2(b.x, b.y + 30.0), 90.0, true):
			b.on_ground = false                                          # il pavimento cede: si continua a cadere
			return
		_slam_land(w)

static func _slam_land(w: Witch) -> void:
	var g := w.g
	w.slamming = false
	w.dash_inv = 0.25
	w.squash = 0.35
	var p := Vector2(w.b.x, w.b.y)
	Sfx.play("slam")
	Sfx.play("boom", 0.7)
	Fx.I.shake(22.0, 0.4)
	Fx.I.pulse(p + Vector2(0.0, -20.0), 420.0, 0.45, Color(0.65, 0.4, 1.0), 2.2, true)
	Fx.I.x.ring(p, 230.0, 0.35, Color(1.8, 1.2, 2.6, 1.0))
	Fx.I.burst(p, 30, {"ang": -PI / 2.0, "spread": 2.9, "speed": [180.0, 700.0], "life": [0.35, 0.9], "size": [8.0, 22.0], "colors": [Color(0.55, 0.5, 0.7), Color(0.7, 0.5, 1.0), Color(0.36, 0.33, 0.5)], "add": false, "grav": 1400.0, "coll": true})
	Boons.hit_area(g, p + Vector2(0.0, -40.0), 205.0, 5, 0.0, true)
	for br in g.barrels:
		if not br.dead and not br.lit and br.center().distance_to(p) < 200.0:
			br.ignite()
	for q in g.projs:
		if not q.owner_p and not q.dead and q.position.distance_to(p) < 220.0:
			q.shot()

# ---------- Scia ardente ----------
static func dash_flame(w: Witch) -> void:
	var g := w.g
	var fy := g.level.floor_below(w.b.x, w.b.y - 30.0, 4)
	if fy > 0.0 and fy - w.b.y < 150.0:
		FirePool.spawn(g, Vector2(w.b.x, fy), 1.8, 30.0, true)
	Boons.hit_area(g, w.mid(), 40.0, 1, 2.4)
