class_name Choices
extends RefCounted
# Le schede di scelta: doni degli altari, reliquiari, grimori, premi dei boss e strade tra un livello e l'altro.
# Una scheda: {kind, id, name, desc, color, tag}.

const PATHS := {
	"scala": ["Scala di pietra", "Una discesa tranquilla,\nsenza sorprese.", Color(0.75, 0.75, 0.9), "Strada sicura"],
	"orda": ["L'Orda", "Molti più nemici,\nma il 50% di ossa in più.", Color(1.0, 0.35, 0.3), "Strada maledetta"],
	"notte": ["Notte fonda", "Il buio è più fitto,\nma il 25% di Cenere in più.", Color(0.45, 0.5, 1.0), "Strada maledetta"],
	"campioni": ["I Campioni", "Tre volte più nemici d'élite:\npiù pericoli, più bottino.", Color(1.0, 0.75, 0.25), "Strada maledetta"],
}

static func boon(id: String) -> Dictionary:
	return {"kind": "boon", "id": id, "name": Boons.NAME[id], "desc": Boons.DESC[id], "color": Boons.COLOR[id], "tag": "Dono"}

static func relic(id: String) -> Dictionary:
	return {"kind": "relic", "id": id, "name": Items.title(id), "desc": Items.desc(id), "color": Items.color(id), "tag": Items.RARITY_NAME[Items.rarity(id)]}

static func arcano(g: Game, id: String) -> Dictionary:
	var up := g.run.arcano == id
	var name := "%s  %s" % [Arcana.NAME[id], Arcana.ROMAN[mini(2, g.run.arcano_lvl) if up else 0]]
	var tag := "Potenzia l'arcano" if up else ("Nuovo arcano" if g.run.arcano == "" else "Sostituisce il tuo arcano")
	return {"kind": "arcano", "id": id, "name": name, "desc": Arcana.DESC[id], "color": Arcana.COLOR[id], "tag": tag}

static func power(id: String) -> Dictionary:
	return {"kind": "power", "id": id, "name": Powers.NAME[id], "desc": Powers.DESC[id], "color": Powers.COLOR[id], "tag": "Potere di movimento"}

static func path(id: String) -> Dictionary:
	var p: Array = PATHS[id]
	return {"kind": "path", "id": id, "name": p[0], "desc": p[1], "color": p[2], "tag": p[3]}

# consegna quello che sta su una scheda
static func take(g: Game, c: Dictionary) -> void:
	match c["kind"]:
		"boon":
			Boons.apply(g, c["id"])
		"relic":
			Items.give(g, c["id"])
		"arcano":
			Arcana.learn(g, c["id"])
		"power":
			Powers.learn(g, c["id"])
		"heart":
			g.player.hp = g.player.max_hp

# ---------- doni degli altari ----------
static func boon_cards(ids: Array) -> Array:
	var out: Array = []
	for id in ids:
		out.append(boon(id))
	return out

static func open_boons(g: Game, ids: Array) -> void:
	var again := func() -> Array: return Choices.boon_cards(Boons.offer(g))
	g.boon_screen.open_cards("Un dono dell'altare", boon_cards(ids), func(c: Dictionary) -> void: Choices.take(g, c), again)

# ---------- reliquie ----------
static func relic_cards(g: Game, n: int, weights: Array) -> Array:
	var ids: Array = []
	for i in n:
		var id := Items.random(g, weights, ids)
		if id != "":
			ids.append(id)
	var out: Array = []
	for id in ids:
		out.append(relic(id))
	return out

static func relic_choice(g: Game, n: int, p_title: String) -> void:
	var weights := [30.0, 55.0, 12.0, 8.0]
	var cards := relic_cards(g, n, weights)
	if cards.is_empty():
		return
	var again := func() -> Array: return Choices.relic_cards(g, n, weights)
	g.boon_screen.open_cards(p_title, cards, func(c: Dictionary) -> void: Choices.take(g, c), again)

# ---------- grimorio ----------
static func arcano_cards(g: Game) -> Array:
	var out: Array = []
	var r := g.run
	if r.arcano != "" and r.arcano_lvl < 3:
		out.append(arcano(g, r.arcano))
	var pool: Array = Arcana.ORDER.duplicate()
	pool.erase(r.arcano)
	pool.shuffle()
	while out.size() < 3 and not pool.is_empty():
		out.append(arcano(g, pool.pop_back()))
	return out

static func arcano_choice(g: Game) -> void:
	var again := func() -> Array: return Choices.arcano_cards(g)
	g.boon_screen.open_cards("Il grimorio si apre", arcano_cards(g), func(c: Dictionary) -> void: Choices.take(g, c), again)

# ---------- premio di un boss: un potere, una reliquia pregiata, un arcano ----------
static func boss_cards(g: Game) -> Array:
	var out: Array = []
	var missing := Powers.missing(g)
	missing.shuffle()
	if not missing.is_empty():
		out.append(power(missing[0]))
	out.append_array(relic_cards(g, 1 if not missing.is_empty() else 2, [0.0, 55.0, 45.0, 0.0]))
	var ac := arcano_cards(g)
	if not ac.is_empty():
		out.append(ac[0])
	return out

static func boss_reward(g: Game, done: Callable) -> void:
	var cards := boss_cards(g)
	if cards.is_empty():
		done.call()
		return
	var pick := func(c: Dictionary) -> void:
		Choices.take(g, c)
		done.call()
	var again := func() -> Array: return Choices.boss_cards(g)
	g.boon_screen.open_cards("Il premio del boss", cards, pick, again)

# ---------- strade ----------
static func path_choice(g: Game, done: Callable) -> void:
	var cursed: Array = ["orda", "notte", "campioni"]
	var a: String = cursed[g.run.rng.randi() % cursed.size()]
	g.boon_screen.open_cards("Quale strada scegli?", [path("scala"), path(a)], func(c: Dictionary) -> void: done.call("" if c["id"] == "scala" else c["id"]))
