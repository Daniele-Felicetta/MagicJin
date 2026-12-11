class_name Boons
extends RefCounted
# I doni degli altari: ogni altare ne offre tre a caso e se ne sceglie uno. Valgono fino alla fine della partita.
# Qui ci sono i dati e gli effetti "speciali"; gli altri doni sono controlli di una riga sparsi nel gioco (g.has_boon).

const ORDER := ["raven", "echo", "blackfire", "thirst", "heart", "voice", "legion", "gale", "shroud", "pyre", "wisps", "kamikaze"]

const NAME := {
	"raven": "Corvo spettrale", "echo": "Eco d'ombra", "blackfire": "Fiamma nera", "thirst": "Sete d'anime",
	"heart": "Cuore di cenere", "voice": "Voce dell'abisso", "legion": "Legione", "gale": "Passo del vento",
	"shroud": "Sudario", "pyre": "Pira funebre", "wisps": "Fuochi fatui", "kamikaze": "Ossa scoppiettanti",
}

const DESC := {
	"raven": "Un corvo di fumo ti segue\ne becca i nemici vicini.",
	"echo": "Il Passo d'ombra lascia\nun'eco che poi esplode.",
	"blackfire": "Le esplosioni di fuoco sono\npiù grandi e l'ustione\npassa da nemico a nemico.",
	"thirst": "Ogni scheletro distrutto\nti restituisce anima.",
	"heart": "Due cuori in più,\nsubito pieni.",
	"voice": "L'energia viola si carica\nin metà tempo\ne consuma meno anima.",
	"legion": "Il Risveglio solleva due servi,\nfino a quattro, che durano\npiù a lungo.",
	"gale": "Scatto più frequente\ne un secondo scatto in aria.",
	"shroud": "Un velo d'ombra assorbe\nil prossimo colpo.\nSi ricrea dopo 30 secondi.",
	"pyre": "Gli scheletri che muoiono\nin fiamme esplodono\ne incendiano chi sta vicino.",
	"wisps": "Cinque anime erranti\ninvece di tre,\ne costano meno.",
	"kamikaze": "I servi esplodono\nquando cadono.",
}

const COLOR := {
	"raven": Color(0.72, 0.55, 1.0), "echo": Color(0.78, 0.6, 1.0), "blackfire": Color(1.0, 0.45, 0.2), "thirst": Color(0.5, 1.0, 0.75),
	"heart": Color(1.0, 0.3, 0.4), "voice": Color(0.7, 0.55, 1.0), "legion": Color(0.4, 1.0, 0.85), "gale": Color(0.6, 0.85, 1.0),
	"shroud": Color(0.65, 0.5, 1.0), "pyre": Color(1.0, 0.6, 0.2), "wisps": Color(0.55, 1.0, 0.7), "kamikaze": Color(0.5, 1.0, 0.8),
}

# tre doni a caso tra quelli non ancora scelti (quattro con "La quarta via" del Santuario)
static func offer(g: Game) -> Array:
	var pool: Array = []
	for id in ORDER:
		if not g.has_boon(id):
			pool.append(id)
	pool.shuffle()
	return pool.slice(0, 4 if g.run != null and Meta.level("quartavia") > 0 else 3)

static func apply(g: Game, id: String) -> void:
	if g.has_boon(id):
		return
	g.boons.append(id)
	var p := g.player
	match id:
		"heart":
			p.max_hp += 2
			p.hp += 2
		"shroud":
			p.shroud_on = true
		"raven":
			Familiar.summon(g)
		"gale":
			p.air_dashes = 2
	var col: Color = COLOR[id]
	Sfx.play("boon")
	Fx.I.pulse(p.mid(), 560.0, 0.9, col, 1.8, true)
	Fx.I.burst(p.mid(), 34, {"speed": [100.0, 520.0], "life": [0.5, 1.2], "size": [6.0, 15.0], "colors": [col, Color.WHITE, col.lightened(0.4)], "grav": -140.0, "drag": 1.4})
	Fx.I.flash(col, 0.3)
	g.banner(NAME[id], 2.6)

# un passo per la strega: eco del Passo d'ombra e ricarica del sudario
static func tick_player(w: Witch, dt: float) -> void:
	var g := w.g
	if w.echo_t > 0.0:
		w.echo_t -= dt
		if randf() < dt * 70.0:
			var a := randf() * TAU
			Fx.I.add_l.spawn(w.echo_pos + Vector2.from_angle(a) * 90.0, -Vector2.from_angle(a) * 160.0, 0.5, 9.0, 3.0, Color(1.3, 0.8, 2.2, 0.9), Color(0.5, 0.3, 1.0, 0.0), 0.0, 0.0, 0, false)
		if w.echo_t <= 0.0:
			echo_blast(g, w.echo_pos)
	if g.has_boon("shroud") and not w.shroud_on:
		w.shroud_cd -= dt
		if w.shroud_cd <= 0.0:
			w.shroud_on = true
			Sfx.play("check", 0.4, 1.5)
			Fx.I.pulse(w.mid(), 260.0, 0.4, Color(0.7, 0.5, 1.0), 1.2, true)

# il sudario para un colpo: true se l'ha assorbito
static func shroud_absorb(w: Witch) -> bool:
	if not w.shroud_on:
		return false
	w.shroud_on = false
	w.shroud_cd = 30.0
	w.inv = 0.7
	Sfx.play("clang", 0.8, 0.7)
	Fx.I.shake(5.0, 0.15)
	Fx.I.pulse(w.mid(), 300.0, 0.35, Color(0.75, 0.55, 1.0), 1.6, true)
	Fx.I.burst(w.mid(), 20, {"speed": [120.0, 480.0], "life": [0.3, 0.7], "size": [6.0, 14.0], "colors": [Color(0.8, 0.65, 1.0), Color.WHITE]})
	w.g.hud_note("Il sudario ha parato il colpo")
	return true

static func echo_blast(g: Game, pos: Vector2) -> void:
	Sfx.play("boom", 0.7, 1.35)
	Fx.I.pulse(pos, 340.0, 0.4, Color(0.7, 0.45, 1.0), 2.0, true)
	Fx.I.shake(6.0, 0.15)
	Fx.I.burst(pos, 24, {"speed": [120.0, 520.0], "life": [0.3, 0.7], "size": [8.0, 18.0], "colors": [Color(0.9, 0.75, 1.0), Color(0.6, 0.35, 1.0), Color.WHITE], "drag": 2.0})
	hit_area(g, pos, 170.0, 3, 0.0, true)

# danno ad area ai nemici vivi (burn > 0 li incendia; spirit: colpisce anche gli spettri)
static func hit_area(g: Game, pos: Vector2, radius: float, dmg: int, burn: float, spirit: bool = false) -> void:
	for e in g.enemies:
		if e.dead or e.untargetable or e.state == "dormant":
			continue
		if (e.mid() - pos).length() < radius + e.b.w * 0.5:
			var o := {"from_x": pos.x, "kb": 0.9, "stun": 0.3}
			if burn > 0.0:
				o["burn"] = burn
			if spirit:
				o["spirit"] = true
			e.hurt(dmg, o)

# dono "fiamma nera": un nemico che brucia accende chi gli sta vicino
static func spread_burn(g: Game, src: Enemy) -> void:
	for e in g.enemies:
		if e == src or e.dead or e.burn_t > 1.0 or e.state == "dormant":
			continue
		if (e.mid() - src.mid()).length() < 120.0:
			e.burn_t = maxf(e.burn_t, 2.6 * e.burn_mul)
			Fx.I.burst(e.mid(), 5, {"speed": [40.0, 200.0], "life": [0.2, 0.5], "size": [6.0, 12.0], "colors": [Color(1.0, 0.65, 0.2), Color(1.0, 0.35, 0.1)], "grav": -200.0})

# dono "pira funebre": chi muore in fiamme esplode
static func pyre(g: Game, pos: Vector2) -> void:
	Sfx.play("boom", 0.8)
	Fx.I.pulse(pos, 320.0, 0.4, Color(1.0, 0.5, 0.15), 1.8, true)
	Fx.I.burst(pos, 18, {"speed": [100.0, 460.0], "life": [0.25, 0.6], "size": [10.0, 22.0], "colors": [Color(1.0, 0.9, 0.6), Color(1.0, 0.55, 0.15)], "drag": 2.5, "grav": -80.0})
	hit_area(g, pos, 140.0, 3, 2.6)
