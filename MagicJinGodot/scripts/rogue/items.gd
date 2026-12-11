class_name Items
extends RefCounted
# Le reliquie della discesa: dati, scelta a caso e consegna. Gli effetti sono sparsi dove servono (run.has).

const COMMON := 0
const RARE := 1
const LEGEND := 2
const CURSED := 3
const RARITY_NAME := ["Reliquia comune", "Reliquia rara", "Reliquia leggendaria", "Reliquia maledetta"]
const PRICE := [40, 70, 130, 80]

const LIST := {
	"boia": [COMMON, "Scure del boia", "+25% ai danni\ndi tutte le magie."],
	"calamaio": [COMMON, "Calamaio nero", "L'anima si rigenera\nil 40% più in fretta."],
	"stivali": [COMMON, "Stivali del fuggiasco", "Corri e scatti\nil 15% più veloce."],
	"ampolla": [COMMON, "Ampolla d'inchiostro", "+30 anima\nmassima."],
	"teschio": [COMMON, "Teschio avido", "+50% di ossa\nraccolte."],
	"obolo": [COMMON, "Obolo di Caronte", "Le bancarelle costano\nil 30% in meno."],
	"lanterna": [COMMON, "Lanterna del becchino", "La mappa di ogni livello\nè già disegnata."],
	"spine": [COMMON, "Rovo di spine", "Chi ti ferisce subisce\nun'esplosione d'ossa."],
	"cuore": [RARE, "Cuore imbalsamato", "+2 cuori,\nsubito pieni."],
	"occhio": [RARE, "Occhio del corvo", "Un colpo su cinque\nè critico: danno doppio."],
	"dente": [RARE, "Dente del lupo", "Ogni 20 nemici abbattuti\nrecuperi un cuore."],
	"brace": [RARE, "Brace eterna", "Le esplosioni di fuoco\nlasciano il terreno in fiamme."],
	"prisma": [RARE, "Prisma viola", "L'energia viola\nsi divide in tre raggi."],
	"campana": [RARE, "Campana dei morti", "Ogni terzo scatto\nsuona un rintocco che ferisce."],
	"clessidra": [RARE, "Clessidra incrinata", "Quando resti con un cuore,\nil tempo rallenta."],
	"gemello": [RARE, "Anima gemella", "Due anime erranti\nin più a ogni lancio."],
	"mantello": [LEGEND, "Mantello di nebbia", "Plani tenendo il salto e,\nogni 20 s, schivi un colpo."],
	"fenice": [LEGEND, "Piuma di fenice", "Una volta ti rialzi\ndalla morte con metà vita."],
	"corona": [LEGEND, "Corona spezzata", "+50% ai danni\ne +1 cuore."],
	"maschera": [CURSED, "Maschera del boia", "+60% ai danni,\nma 2 cuori in meno."],
	"patto": [CURSED, "Patto d'inchiostro", "L'anima si rigenera il doppio,\nma perdi un cuore."],
	"avidita": [CURSED, "Moneta maledetta", "Ossa raddoppiate, ma i nemici\nhanno il 30% di vita in più."],
}

const COLORS := [Color(0.75, 0.82, 0.95), Color(0.45, 0.75, 1.0), Color(1.0, 0.75, 0.3), Color(1.0, 0.3, 0.45)]

static func rarity(id: String) -> int:
	return LIST[id][0]

static func title(id: String) -> String:
	return LIST[id][1]

static func desc(id: String) -> String:
	return LIST[id][2]

static func color(id: String) -> Color:
	return COLORS[rarity(id)]

# reliquia a caso non ancora posseduta, pesata per rarita'; "" se non ne restano
static func random(g: Game, weights: Array = [60.0, 30.0, 6.0, 4.0], skip: Array = []) -> String:
	var pool: Array = []
	var total := 0.0
	for id in LIST:
		if g.run.has(id) or skip.has(id):
			continue
		var w := float(weights[rarity(id)])
		if w > 0.0:
			pool.append([id, w])
			total += w
	if pool.is_empty():
		return ""
	var x := randf() * total
	for e in pool:
		x -= float(e[1])
		if x <= 0.0:
			return e[0]
	return pool[pool.size() - 1][0]

static func price(g: Game, id: String) -> int:
	return roundi(PRICE[rarity(id)] * g.run.price_mul())

static func give(g: Game, id: String) -> void:
	if id == "" or g.run.has(id):
		return
	g.run.items.append(id)
	var p := g.player
	var before_hp := p.max_hp
	p.update_limits()
	if p.max_hp > before_hp:
		p.heal(p.max_hp - before_hp)
	match id:
		"ampolla":
			p.mana = p.max_mana
		"fenice":
			g.run.phoenix_relic = true
		"lanterna":
			g.director.reveal_map()
	var col := color(id)
	Sfx.play("relic")
	Fx.I.pulse(p.mid(), 480.0, 0.8, col, 1.6, true)
	Fx.I.burst(p.mid(), 30, {"speed": [100.0, 480.0], "life": [0.4, 1.0], "size": [6.0, 14.0], "colors": [col, Color.WHITE], "grav": -120.0, "drag": 1.4})
	g.banner(title(id), 2.6, desc(id).replace("\n", " "))
