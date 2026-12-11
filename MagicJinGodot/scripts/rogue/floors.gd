class_name Floors
extends RefCounted
# I quattro piani della discesa: nomi, materiale, misure dei livelli, nemici, trappole e boss.

const COUNT := 4
const ROMAN := ["I", "II", "III", "IV"]
const LEVELS_PER_FLOOR := 2        # livelli di dungeon prima dell'arena del boss

const LIST := [
	{"name": "Il Cimitero Maledetto", "sub": "Le lapidi sussurrano il tuo nome.", "mat": 0, "outdoor": true,
		"grids": [[4, 2], [5, 2]], "boss": "digger", "boss_name": "Il Becchino", "boss_cenere": 30,
		"ground": ["warrior", "warrior", "warrior", "warrior", "bomber"], "ranged": ["archer", "archer", "archer", "rifle"],
		"air": ["bat"], "per_room": [1, 3], "elite": 0.03, "hp": 1.0, "traps": 0.0},
	{"name": "Le Catacombe", "sub": "Ogni passo rimbomba tra le ossa.", "mat": 1, "outdoor": false,
		"grids": [[5, 3], [5, 3]], "boss": "lady", "boss_name": "La Dama Pallida", "boss_cenere": 40,
		"ground": ["warrior", "warrior", "shield", "bomber", "rifle"], "ranged": ["archer", "archer", "rifle"],
		"air": ["ghost", "bat", "bat"], "per_room": [2, 3], "elite": 0.08, "hp": 1.25, "traps": 0.35},
	{"name": "L'Ossario", "sub": "Mille teschi, e nessuno ricorda il proprio nome.", "mat": 2, "outdoor": false,
		"grids": [[5, 3], [6, 3]], "boss": "wyrm", "boss_name": "La Serpe d'Ossa", "boss_cenere": 50,
		"ground": ["warrior", "shield", "shield", "bomber", "rifle", "colossus"], "ranged": ["archer", "rifle", "rifle"],
		"air": ["ghost", "ghost", "bat"], "per_room": [2, 4], "elite": 0.12, "hp": 1.55, "traps": 0.5},
	{"name": "La Sala del Re", "sub": "Qui il silenzio pesa come una corona.", "mat": 3, "outdoor": false,
		"grids": [[5, 3], [6, 3]], "boss": "king", "boss_name": "Il Re delle Ossa", "boss_cenere": 80,
		"ground": ["shield", "shield", "warrior", "warrior", "bomber", "colossus"], "ranged": ["rifle", "rifle", "archer"],
		"air": ["ghost"], "per_room": [3, 4], "elite": 0.18, "hp": 1.9, "traps": 0.6},
]

static func info(i: int) -> Dictionary:
	return LIST[clampi(i, 0, COUNT - 1)]

static func pick(pool: Array, rng: RandomNumberGenerator) -> String:
	return pool[rng.randi() % pool.size()]
