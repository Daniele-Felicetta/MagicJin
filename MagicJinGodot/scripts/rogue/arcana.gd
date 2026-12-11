class_name Arcana
extends RefCounted
# Gli arcani: magie potenti a ricarica (tasto Q), una alla volta, potenziabili fino al grado III.

const ORDER := ["fulmine", "gelo", "vortice", "scudo", "meteore", "spettro"]
const NAME := {"fulmine": "Catena di fulmini", "gelo": "Nova di gelo", "vortice": "Vortice d'ossa", "scudo": "Ronda d'ossa", "meteore": "Pioggia di meteore", "spettro": "Forma spettrale"}
const DESC := {
	"fulmine": "Un fulmine salta\nfra sei nemici.",
	"gelo": "Un'onda gelida congela\ni nemici intorno\ne spegne i loro colpi.",
	"vortice": "Un gorgo che risucchia\ni nemici e poi esplode.",
	"scudo": "Sei ossa ti girano attorno:\nfermano i colpi\ne feriscono chi si avvicina.",
	"meteore": "Dieci meteore di fuoco\ncadono dall'alto.",
	"spettro": "Per pochi secondi sei\nintoccabile, veloce\ne bruci chi attraversi.",
}
const COLOR := {"fulmine": Color(0.6, 0.8, 1.0), "gelo": Color(0.55, 0.9, 1.0), "vortice": Color(0.7, 0.5, 1.0), "scudo": Color(0.95, 0.9, 0.75), "meteore": Color(1.0, 0.55, 0.2), "spettro": Color(0.55, 1.0, 0.8)}
const CD := {"fulmine": 7.0, "gelo": 12.0, "vortice": 14.0, "scudo": 16.0, "meteore": 18.0, "spettro": 15.0}
const ROMAN := ["I", "II", "III"]

static func random(rng: RandomNumberGenerator, skip: String = "") -> String:
	var pool: Array = ORDER.duplicate()
	pool.erase(skip)
	return pool[rng.randi() % pool.size()]

# impara un arcano; lo stesso arcano sale di grado
static func learn(g: Game, id: String, announce: bool = true) -> void:
	var r := g.run
	if r.arcano == id:
		r.arcano_lvl = mini(3, r.arcano_lvl + 1)
	else:
		r.arcano = id
		r.arcano_lvl = 1
	g.player.cd_arcano = 0.0
	if announce:
		var col: Color = COLOR[id]
		Sfx.play("boon")
		Fx.I.pulse(g.player.mid(), 520.0, 0.8, col, 1.7, true)
		g.banner("%s  %s" % [NAME[id], ROMAN[r.arcano_lvl - 1]], 3.0, "Premi  Q  per lanciarla")

static func level(g: Game) -> int:
	return g.run.arcano_lvl

static func dmg(g: Game, base: float) -> int:
	return roundi(base * (1.0 + 0.35 * float(level(g) - 1)))

static func cooldown(g: Game) -> float:
	return float(CD[g.run.arcano]) * (1.0 - 0.12 * float(level(g) - 1))

static func cast(g: Game, w: Witch) -> void:
	var id := g.run.arcano
	match id:
		"fulmine":
			ChainBolt.cast(g, w)
		"gelo":
			_frost(g, w)
		"vortice":
			Vortex.cast(g, w)
		"scudo":
			BoneWard.cast(g, w)
		"meteore":
			MeteorStorm.cast(g, w)
		"spettro":
			SpectreForm.cast(g, w)
	w.cd_arcano = cooldown(g)
	w.cast_t = 0.3
	w.last_spell = "arcane"

static func _frost(g: Game, w: Witch) -> void:
	var m := w.mid()
	var r := 400.0 + 40.0 * float(level(g))
	Sfx.play("arcane_big", 1.0, 1.4)
	Sfx.play("clang", 0.5, 1.8)
	Fx.I.shake(10.0, 0.3)
	Fx.I.flash(Color(0.6, 0.9, 1.0), 0.35)
	Fx.I.pulse(m, r * 1.4, 0.6, Color(0.5, 0.85, 1.0), 2.2, true)
	Fx.I.x.ring(m, r, 0.45, Color(1.2, 2.0, 2.6, 1.0))
	Fx.I.burst(m, 70, {"speed": [200.0, 900.0], "life": [0.5, 1.1], "size": [5.0, 13.0], "colors": [Color(0.8, 0.95, 1.0), Color(0.55, 0.8, 1.0), Color.WHITE], "drag": 2.4, "grav": 120.0})
	for e in g.enemies:
		if e.dead or e.untargetable or (e.mid() - m).length() > r:
			continue
		e.hurt(dmg(g, 2.0), {"from_x": m.x, "kb": 0.0, "stun": 0.2, "spirit": true})
		if not e.dead:
			e.freeze_t = 1.2 if e is BossBase else 2.6 + 0.5 * float(level(g))
			e.burn_t = 0.0
	for q in g.projs:
		if not q.owner_p and not q.dead and q.position.distance_to(m) < r:
			q.shot()
