class_name Meta
extends RefCounted
# Progressi permanenti tra una discesa e l'altra: Cenere, potenziamenti del Santuario e primati.
# Salvati in user://progressi.cfg (mai nelle prove con argomenti di sviluppo: Settings.dev).

const PATH := "user://progressi.cfg"
const UPGRADES := [
	{"id": "vigore", "name": "Vigore della cripta", "desc": "+1 cuore all'inizio di ogni discesa", "costs": [40, 90, 160]},
	{"id": "pozzo", "name": "Pozzo d'inchiostro", "desc": "+10 anima massima", "costs": [30, 70, 130]},
	{"id": "fame", "name": "Fame di cenere", "desc": "+15% Cenere raccolta", "costs": [50, 100, 180]},
	{"id": "borsa", "name": "Borsa del becchino", "desc": "+25 ossa all'inizio", "costs": [25, 60, 100]},
	{"id": "presagio", "name": "Presagio", "desc": "Rimescola una scelta (R) una volta in più", "costs": [60, 140]},
	{"id": "quartavia", "name": "La quarta via", "desc": "Quattro doni tra cui scegliere agli altari", "costs": [150]},
	{"id": "grimorio", "name": "Grimorio di famiglia", "desc": "Inizi la discesa con un arcano a caso", "costs": [120]},
	{"id": "mercante", "name": "Amica dei mercanti", "desc": "-15% sui prezzi delle bancarelle", "costs": [50, 110]},
	{"id": "fenice", "name": "Cuore di fenice", "desc": "Una volta per discesa ti rialzi dalla morte", "costs": [250]},
]

static var cenere := 0
static var levels := {}
static var runs := 0
static var wins := 0
static var best_depth := -1
static var best_time := 0.0
static var best_score := 0
static var loaded := false

static func load_all() -> void:
	loaded = true
	cenere = 0
	levels = {}
	runs = 0
	wins = 0
	best_depth = -1
	best_time = 0.0
	best_score = 0
	if Settings.dev:
		return
	var c := ConfigFile.new()
	if c.load(PATH) != OK:
		return
	cenere = int(c.get_value("santuario", "cenere", 0))
	for u in UPGRADES:
		var id: String = u["id"]
		levels[id] = clampi(int(c.get_value("potenziamenti", id, 0)), 0, (u["costs"] as Array).size())
	runs = int(c.get_value("primati", "discese", 0))
	wins = int(c.get_value("primati", "vittorie", 0))
	best_depth = int(c.get_value("primati", "profondita", -1))
	best_time = float(c.get_value("primati", "tempo", 0.0))
	best_score = int(c.get_value("primati", "punti", 0))

static func save() -> void:
	if Settings.dev:
		return
	var c := ConfigFile.new()
	c.set_value("santuario", "cenere", cenere)
	for id in levels:
		c.set_value("potenziamenti", id, levels[id])
	c.set_value("primati", "discese", runs)
	c.set_value("primati", "vittorie", wins)
	c.set_value("primati", "profondita", best_depth)
	c.set_value("primati", "tempo", best_time)
	c.set_value("primati", "punti", best_score)
	c.save(PATH)

static func level(id: String) -> int:
	return int(levels.get(id, 0))

static func upgrade(id: String) -> Dictionary:
	for u in UPGRADES:
		if u["id"] == id:
			return u
	return {}

# prezzo del prossimo gradino, -1 se gia' al massimo
static func cost(id: String) -> int:
	var costs: Array = upgrade(id).get("costs", [])
	var l := level(id)
	return int(costs[l]) if l < costs.size() else -1

static func buy(id: String) -> bool:
	var c := cost(id)
	if c < 0 or cenere < c:
		return false
	cenere -= c
	levels[id] = level(id) + 1
	save()
	return true

# fine di una discesa: la cenere raccolta va al Santuario e si aggiornano i primati
static func bank(r: Run, score: int) -> void:
	if r.banked:
		return
	r.banked = true
	cenere += r.cenere
	runs += 1
	if r.result == "vittoria":
		wins += 1
		if best_time <= 0.0 or r.time < best_time:
			best_time = r.time
	best_depth = maxi(best_depth, r.depth())
	best_score = maxi(best_score, score)
	save()
